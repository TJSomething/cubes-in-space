.PHONY: all clean build deploy docker-test pull-submodules

NPD=--no-print-directory
ROOT_APP_ARTIFACT=out/root-app-tmp/x86_64-unknown-linux-musl/release/

all: build

build: out/root-app/cubes-in-space out/gametime/GameTime

deploy:
	fly deploy

docker-test: build
	docker run --env-file ./.env -p 8080:8080 -it $$(docker build -q .)

clean:
	rm -rf out build deps target
	cd GameTime; dotnet clean

pull-submodules:
	git submodule foreach --recursive git pull

$(ROOT_APP_ARTIFACT): src/* Cargo.toml Cargo.lock
	mkdir -p out
	cargo build --target-dir out/root-app-tmp --release --target x86_64-unknown-linux-musl

out/root-app/cubes-in-space: $(ROOT_APP_ARTIFACT)
	mkdir -p out/root-app
	cp $(ROOT_APP_ARTIFACT)/cubes-in-space out/root-app/cubes-in-space

out/gametime/GameTime: GameTime/*
	cd GameTime; \
		dotnet publish ./GameTime.fsproj \
			--configuration Release \
			--runtime linux-musl-x64 \
			-p:StaticLink=true \
			--output ../out/gametime
