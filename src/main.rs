#[macro_use] extern crate rocket;

use rocket::http::ContentType;
use std::path::PathBuf;
use include_dir::{include_dir, Dir};
use std::include_str;
use anyhow::Result;
use reqwest::Url;
use rocket_dyn_templates::{context, Template, Templating};
use rand;
use serde_json;

static STREAM_SERVICES: &[&str] = &[
    "Hulu",
    "Funimation",
    "Crunchyroll",
    "CONtv",
    "Netflix",
    "HIDIVE",
    "TubiTV",
    "Amazon",
    "YouTube",
    "AnimeLab",
    "VRV",
];

#[get("/anime")]
fn select_anime() -> Template {
    Template::render("select.html", context! {
        stream_services: STREAM_SERVICES,
    })
}

async fn get_anime(streamers: &Vec<&str>, offset: u64) -> Result<serde_json::Value> {
    let url = Url::parse_with_params(
        "https://kitsu.io/api/edge/anime",
        &[
            ("page[offset]", offset.to_string()),
            ("fields[anime]", "slug".to_string()),
            ("page[limit]", "1".to_string()),
            ("filter[streamers]", streamers.join(",")),
            ("sort", "-user_count".to_string()),
        ]
    )?;

    let response = reqwest::get(url).await?;
    let json = response.json::<serde_json::Value>().await;
    json.map_err(anyhow::Error::msg)
}

#[get("/anime/random?<streamers>")]
async fn random_anime(streamers: Vec<&str>) -> Template {
    let list_response = get_anime(&streamers, 0).await;

    let Ok(list_response) = list_response else {
        return Template::render("select.html", context! {
            stream_services: STREAM_SERVICES,
        });
    };

    let anime_count = list_response["meta"]["count"].as_u64();

    let Some(anime_count) = anime_count else {
        return Template::render("select.html", context! {
            stream_services: STREAM_SERVICES,
        });
    };

    let offset = rand::random_range(0..anime_count);

    let selected_anime_response = get_anime(&streamers, offset).await;

    let Ok(selected_anime_response) = selected_anime_response else {
        return Template::render("select.html", context! {
            stream_services: STREAM_SERVICES,
        });
    };

    let slug = selected_anime_response["data"][0]["attributes"]["slug"].as_str();

    let Some(slug) = slug else {
        return Template::render("select.html", context! {
            stream_services: STREAM_SERVICES,
        });
    };

    Template::render("random.html", context!{
        slug: slug,
    })
}

#[rocket::get("/<path..>", rank = 100)]
async fn root_app(path: PathBuf) -> Option<(ContentType, &'static [u8])> {
    static PROJECT_DIR: Dir<'_> = include_dir!("$CARGO_MANIFEST_DIR/src/cubes/");

    let file = 
        if path.as_os_str().is_empty() {
            Some(&PROJECT_DIR)
        } else {
            PROJECT_DIR.get_dir(&path)
        }
        .and_then(
            |_| {
                let index = path.as_path().join("index.html");
                PROJECT_DIR.get_file(index)
            }
        )
        .or_else(|| PROJECT_DIR.get_file(&path))?;

    let data = file.contents();

    let content_type = file.path()
        .extension()
        .and_then(|e| e.to_str())
        .and_then(ContentType::from_extension)
        .unwrap_or(ContentType::Binary);

    Some((content_type, data))
}

#[launch]
fn rocket() -> _ {
    let figment = rocket::Config::figment()
        .merge(("template_dir", "."));

    rocket::custom(figment)
        .attach(Templating::init(|engines| {
            let mut templates = Vec::new();
            templates.push(("template.html", include_str!("anime/templates/template.html")));
            templates.push(("select.html", include_str!("anime/templates/select.html")));
            templates.push(("random.html", include_str!("anime/templates/random.html")));
            engines.tera.add_raw_templates(templates).unwrap();
        }))
        .mount("/", routes![root_app, random_anime, select_anime])
}
