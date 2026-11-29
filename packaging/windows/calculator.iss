#ifndef AppVersion
  #error AppVersion must be provided by the build
#endif
#ifndef PackageDir
  #error PackageDir must point to the staged portable package
#endif

[Setup]
AppId=io.github.Franek2009.OpenCalculator
AppName=Open Calculator
AppVersion={#AppVersion}
AppPublisher=Franek2009
AppPublisherURL=https://github.com/Franek2009/OpenCalculator
DefaultDirName={localappdata}\Programs\OpenCalculator
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
DisableProgramGroupPage=yes
UninstallDisplayIcon={app}\bin\OpenCalculator.exe
SetupIconFile=calculator.ico
OutputBaseFilename=OpenCalculator-windows-x86_64-setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
CloseApplications=yes
RestartApplications=no

[Files]
Source: "{#PackageDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\Open Calculator"; Filename: "{app}\bin\OpenCalculator.exe"; WorkingDir: "{app}\bin"
