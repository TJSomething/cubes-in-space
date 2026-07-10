This is the build for the container for https://cubesin.space/, hosted by Fly.io.

The container uses [Dinit](https://davmac.org/projects/dinit/) to run
[Haproxy](https://www.haproxy.org/) and a couple app servers.

There's a little Rocket app written in Rust that's used to host a static root
page and my random anime selector.

There's also [GameTime](https://github.com/TJSomething/GameTime/), an app that
extract board game play data from [BoardGameGeek](https://boardgamegeek.com/)
to transform statistics.
