<h1 align="center"><i>snapshot ❛<b>Say cheese!</b>❜</i></h1>

<p align="center">
    <i>Keep expected output in ordinary files.</i>
    <br><br><br>
    <img src="./docs/arturo-light-mode.png#gh-light-mode-only" alt="Arturo logo" width="20" />
    <img src="./docs/arturo-dark-mode.png#gh-dark-mode-only" alt="Arturo logo" width="20" />
    <br>
    <b>~ CODE IS ART ~</b>
    <br><br>
</p>

<p align="center">
    <a href="https://arturo-lang.io/"><img src="https://img.shields.io/badge/language-Arturo-000000?style=flat&amp;colorA=000000&amp;colorB=000000" alt="Language: Arturo" /></a>
    <a href="LICENSE"><img src="https://img.shields.io/github/license/RickBarretto/unitt-snapshot?style=flat&amp;colorA=000000&amp;colorB=000000" alt="MIT License" /></a>
    <a href="https://github.com/RickBarretto/unitt-snapshot/actions"><img src="https://img.shields.io/github/actions/workflow/status/RickBarretto/unitt-snapshot/test.yml?style=flat&amp;colorA=000000&amp;colorB=000000" alt="CI status" /></a>
</p>

Compare generated output against committed fixtures with **snapshot**, a plugin
for [Unitt].

~~~~ arturo
renderButton: $[label] -> "<button>" ++ label ++ "</button>"

describe "HTML generation" [
    it "renders a button" [
        snapshot "button.html" renderButton "Submit"
    ]
]
~~~~

> [!IMPORTANT]
> Requires **Arturo 0.11 or later** and **Unitt 4.0.0 or later**.

[At a glance](#at-a-glance) · [Installation](#installation) ·
[Quick start](#quick-start) · [Run tests](#run-tests) ·
[Write tests](#write-tests) · [Use from Arturo](#use-from-arturo) ·
[Documentation](#documentation)

[Unitt]: https://github.com/RickBarretto/unitt


At a glance
-----------

~~~~ text
specs/html.spec.art
  HTML generation
    FAIL    renders a button
      FAIL    Snapshot: button.html
        Line 1, column 9
        - "<button>Submit</button>"
        + "<button>Cancel</button>"
~~~~

Review changes with Git and inspect snapshots with the tools you already use
for their file formats.


Installation
------------

~~~~ sh
arturo -p install snapshot
~~~~

Keep Arturo’s package binaries directory on your PATH so you can run `unitt`
and `snapshot`.


Quick start
-----------

Save the opening example as `specs/html.spec.art`. Add the plugin to your
project’s `config.art`.

~~~~ arturo
plugins: ["snapshot"]
~~~~

Run these commands from the project root. The first creates
`specs/snapshots/button.html`, and the second checks it. Commit the snapshot
alongside the spec.

~~~~ sh
snapshot update --file specs/html.spec.art
unitt
~~~~

Change `"Submit"` to `"Cancel"` and rerun `unitt` to see the diff.


Run tests
---------

~~~~ sh
unitt
unitt --reporter json
snapshot update --file specs/html.spec.art
~~~~

| Snapshot  | `unitt` | `snapshot update` |
| --------- | ------- | ----------------- |
| Missing   | Fails   | Creates           |
| Matching  | Passes  | Passes            |
| Different | Fails   | Replaces          |


Write tests
-----------

Call `snapshot` inside a Unitt case. Give each snapshot a unique filename
relative to `specs/snapshots`. Use a nested path if several specs need the same
basename.

~~~~ arturo
snapshot "button.html" "<button>Submit</button>"
snapshot.json "user.json" #[name: "Ada"]
snapshot.art "config.art" #[enabled: true]
snapshot.binary "logo.png" read.binary "assets/logo.png"
~~~~


Use from Arturo
---------------

Import each package on its own line.

~~~~ arturo
import "unitt"!
import "snapshot"!

it "greets Arturo" [
    snapshot "greeting.txt" "Hello, Arturo"
]

unitt\report 'full
~~~~


Documentation
-------------

 -  [Snapshot API](docs/API.md)
 -  [Command line](docs/CLI.md)
 -  [Programmatic usage and reporting](docs/PROGRAMMATIC.md)
 -  [Standalone example](example)
 -  [More examples](specs)
 -  [Contributing](CONTRIBUTING.md)
 -  [Changelog](CHANGELOG.md)
