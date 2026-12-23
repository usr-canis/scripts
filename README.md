# scripts
scripts i use which make my overall workflow go easy with terminal.

To ease out things wih admin privileges it is highly recommended to use [gsudo](https://github.com/gerardog/gsudo)

# ern.sh
This bash script starts a new Express + React project. It asks for a name, then creates:

```
<name>/
  client/   React app, with axios and react-router-dom
  server/   Express, with an empty server.js and models, middleware, controllers and routes folders
```

``` bash
bash ern.sh
```

It stops if a folder with that name already exists, or if any step fails. If it stops part way, delete the new folder before trying again.

## Prerequisites
* [Node.js](https://nodejs.org), which includes npm and npx
* internet access

The React app comes from create-react-app, which still works but is no longer maintained.

# zipExtractor.ps1
This PowerShell script extracts the contents of a specified zip file to a directory within the "C:\User Programs" directory. This way it makes it easy to find all executables in one place.

``` powershell
zipExtractor.ps1 [path to zip]
```

The new directory is named after the zip file. If it already exists, the script stops and changes nothing.

## Prerequisites
* powershell 5.0 or later
* admin privileges, if your account can't write to "C:\User Programs"

# addPath.ps1
This PowerShell script adds the current working directory to the system's PATH environment variable in Windows.
``` powershell
addPath.ps1
```

It skips directories that are already there and leaves the other entries as they are. Open a new terminal afterwards to use the new PATH.

## Prerequisites
* powershell 5.0 or later
* admin privileges
