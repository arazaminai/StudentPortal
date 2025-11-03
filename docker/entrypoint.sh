#!/bin/sh
set -e

# Respect hosting platform port if provided, else default to 8080
PORT_TO_USE=${PORT:-8080}
export ASPNETCORE_URLS="http://0.0.0.0:${PORT_TO_USE}"

exec dotnet Pgrsms.dll
