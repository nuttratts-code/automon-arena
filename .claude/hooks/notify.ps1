# Set 368c 5d (owner D1): Windows toast when Claude waits (permission prompt / idle). Called by notify.sh.
# Built-in WinRT toast API of Windows PowerShell 5.1 only (no module). Text comes from env AM_NOTIFY_MSG, XML-escaped.
# ASCII only in this file (PowerShell 5.1 reads a BOM-less file as ANSI).
$msg = $env:AM_NOTIFY_MSG
if (-not $msg) { $msg = 'Claude is waiting for you' }
if ($msg.Length -gt 200) { $msg = $msg.Substring(0, 200) }
$t = [Security.SecurityElement]::Escape('Automon Arena - Claude')
$b = [Security.SecurityElement]::Escape($msg)
try {
  [void][Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime]
  [void][Windows.Data.Xml.Dom.XmlDocument, Windows.Data.Xml.Dom.XmlDocument, ContentType = WindowsRuntime]
  $x = New-Object Windows.Data.Xml.Dom.XmlDocument
  $x.LoadXml("<toast><visual><binding template='ToastGeneric'><text>$t</text><text>$b</text></binding></visual></toast>")
  $app = '{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe'
  [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($app).Show([Windows.UI.Notifications.ToastNotification]::new($x))
} catch { exit 0 }
