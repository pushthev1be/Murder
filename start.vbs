' Starts murder in the background (no console window). Use stop.cmd to stop it.
Set sh = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
dir = fso.GetParentFolderName(WScript.ScriptFullName)
sh.CurrentDirectory = dir

' the log goes into data\, which must exist before cmd can redirect into it
If Not fso.FolderExists(dir & "\data") Then fso.CreateFolder(dir & "\data")

' everything below runs hidden, so say so plainly when it can't start
If sh.Run("cmd /c where node >nul 2>nul", 0, True) <> 0 Then
  MsgBox "murder needs Node.js 18 or newer." & vbCrLf & vbCrLf & "Install it from https://nodejs.org, then run start.cmd again.", vbExclamation, "murder"
  WScript.Quit 1
End If
If Not fso.FolderExists(dir & "\node_modules\ws") Then
  MsgBox "murder's packages aren't installed yet." & vbCrLf & vbCrLf & "Open a terminal in this folder, run  npm install  and then start.cmd again.", vbExclamation, "murder"
  WScript.Quit 1
End If

sh.Run "cmd /c node server.js >> """ & dir & "\data\desk.log"" 2>&1", 0, False
