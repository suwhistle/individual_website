Option Explicit

Dim shell, files, folder, pidPath, pidFile, pid, command
Set shell = CreateObject("WScript.Shell")
Set files = CreateObject("Scripting.FileSystemObject")
folder = files.GetParentFolderName(WScript.ScriptFullName)
pidPath = folder & "\.local-server.pid"

If Not files.FileExists(pidPath) Then
  WScript.Quit 0
End If

Set pidFile = files.OpenTextFile(pidPath, 1)
pid = Trim(pidFile.ReadAll)
pidFile.Close

If pid <> "" And IsNumeric(pid) Then
  command = "taskkill /PID " & pid & " /T /F"
  shell.Run command, 0, True
End If

If files.FileExists(pidPath) Then files.DeleteFile pidPath, True
