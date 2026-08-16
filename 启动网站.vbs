Option Explicit

Dim shell, files, folder, nodePath, serverPath, command
Set shell = CreateObject("WScript.Shell")
Set files = CreateObject("Scripting.FileSystemObject")
folder = files.GetParentFolderName(WScript.ScriptFullName)
nodePath = shell.ExpandEnvironmentStrings("%ProgramFiles%") & "\nodejs\node.exe"

If Not files.FileExists(nodePath) Then
  nodePath = "D:\Nodejs\node.exe"
End If

If Not files.FileExists(nodePath) Then
  MsgBox "Node.js was not found. Please install Node.js and try again.", 16, "Unable to start"
  WScript.Quit 1
End If

serverPath = folder & "\scripts\local-server.cjs"
command = """" & nodePath & """ """ & serverPath & """"
shell.Run command, 0, False
