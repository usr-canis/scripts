# Adds the current directory to the system PATH.
$ErrorActionPreference = "Stop"

try {
  # Changing the system PATH needs admin privileges
  $Identity = [Security.Principal.WindowsIdentity]::GetCurrent()
  $Principal = New-Object Security.Principal.WindowsPrincipal($Identity)
  if (-not $Principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
      throw "Admin privileges are needed. Run 'gsudo addPath.ps1' or open PowerShell as administrator."
  }

  # Use the directory the shell is in. [Environment]::CurrentDirectory does not follow cd.
  $Directory = (Get-Location -PSProvider FileSystem).ProviderPath
  if ($Directory.Contains(";")) {
      throw "The directory name contains ';', which PATH uses to separate entries."
  }

  $Key = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey("SYSTEM\CurrentControlSet\Control\Session Manager\Environment", $true)
  try {
      # Read the value unexpanded, so entries such as %SystemRoot% are kept as they are
      $CurrentValue = $Key.GetValue("Path", $null, [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
      if (-not $CurrentValue) {
          throw "The system PATH could not be read, so nothing was changed."
      }

      # Compare whole entries, ignoring case, quotes and a trailing backslash
      $Entries = $CurrentValue -split ";" | ForEach-Object {
          [Environment]::ExpandEnvironmentVariables($_).Trim().Trim('"').TrimEnd("\")
      }
      if ($Entries -contains $Directory.TrimEnd("\")) {
          Write-Host "The current directory is already present in the system PATH: $Directory"
          return
      }

      $NewValue = $CurrentValue.TrimEnd(";") + ";" + $Directory
      if ($NewValue.Length -gt 32767) {
          throw "The system PATH would be longer than Windows allows. Remove old entries first."
      }

      $Key.SetValue("Path", $NewValue, $Key.GetValueKind("Path"))
  } finally {
      if ($Key) { $Key.Close() }
  }

  # Tell running programs that the environment changed. Clearing a variable that
  # does not exist changes nothing, but Windows still sends the message.
  [Environment]::SetEnvironmentVariable("addPath_refresh", $null, "User")

  Write-Host "Added to the system PATH: $Directory"
  Write-Host "Open a new terminal to use it."
} catch {
  Write-Host "The current directory was not added to the system PATH:`n$($_.Exception.Message)" -ForegroundColor Red
  exit 1
}
