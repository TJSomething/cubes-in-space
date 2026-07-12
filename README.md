This is the build for the container for https://cubesin.space/, hosted by
[Fly.io](https://fly.io). As long as I keep the whole container under 256 MB of
RAM, it's free. But that constitutes a challenge in itself.

## Build

Requirements:

- [flyctl](https://fly.io/docs/flyctl/install/)
- [Rust](https://rustup.rs/)
- [dotnet](https://dotnet.microsoft.com/en-us/download)
- [Make](https://en.wikipedia.org/wiki/Make_(software))

Quick command to deploy:

```
fly status # ensures that you're logged in
make clean && make pull-submodules && make build && make deploy
```

## Architecture

The container uses [Dinit](https://davmac.org/projects/dinit/) to run
[Haproxy](https://www.haproxy.org/) and a couple app servers. Those are both
pretty small.

There's a little Rocket app written in Rust that's used to host a static root
page and my random anime selector. Rocket was the least memory intensive web
framework that looked nice to use.

There's also [GameTime](https://github.com/TJSomething/GameTime/), an F#
ASP.NET app that extract board game play data from
[BoardGameGeek](https://boardgamegeek.com/) to transform statistics. This uses
most of the RAM.
