Contributing
============

Run these commands from the repository root with Arturo 0.11 and Unitt 4.0.0
installed.

~~~~ sh
unitt
bash tests/integration.sh
~~~~

The integration suite uses Bash, Python 3 and the Unitt CLI. It stages the
package in a temporary home and exercises the installed-package import name and
the update command.
