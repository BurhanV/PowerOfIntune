You would hit Shift+F10 to open command prompt.
If not working try Fn+Shift+F10
type powershell
type Set-ExecutionPolicy Bypass
I am using a community method to upload the hardware hash directly to my tenant, this is most easy and suitable/adopted method by enterprise, while they may not use the same powershell file, and can have their own customized.
Set-ExecutionPolicy Bypass
Install-Script Get-WindowsAutopilotInfoCommunity
Get-WindowsAutopilotInfoCommunity.ps1 -Online

Once you do this, it will ask for your admin credentials to upload the hardware hash. Follow the instructions to upload it.

Once it is uploaded, go to Intune tenant > Devices > Enrollments > Devices and look for your machine as per the serial number. It should be visible there.
Now refresh or click on Sync so that autopilot profile is assigned to the device. 
Device would also get visible on Entra by this state, however, the entra object would be in the disabled state for now as it is just a syntetic record and it would get enabled only when machine performs a restart.
Once device is restarted (you can use the same powershell or command prompt to restart the machine - shutdown /r, this is the command to restart post autopilot profile is assigned). Restart is important for autopilot to trigger.
Autopilot profile might take some time to assign, and in the meantime if you want you can also install the QEMU SPICE GUEST Agent.
Type explorer on the command prompt and hit enter, then click on the Guest drive and install the application. The screen will get refreshed once finished.

Post device restarts, it will undergo windows updates to check latest ones.
In the background device is connecting with DDS to get the autopilot profile. Device might restart couple of times in this process. Based on that JSON is pushed on the machine by the MDM server and it will prompt to sign in using their tenant credentials. 

Once you've enter the credentials, it will go through ESP page and as per settings defined, it will take time to deploy all the apps, config, certs, etc. 
It will complete all the setup and this is the last stage mostly wherein it will can take upto 10-20 final minutes as per deployments. Once this stage is completed, user will get the access to the machine. 
While in the production environment, we have seen that this is the page where most of the failures happen, and this can be due to conflicting policies, apps or could be network or other transient or non-transient issues. 
If the issue persists, the easiest way is to troubleshoot by collecting the MDM logs.
You can again open command prompt here and type
cd "c:\Users\Public\Documents\MDMDiagnostics" then type mdmdiagnosticstool.exe -area "DeviceEnrollment;DeviceProvisioning;Autopilot" -zip "c:\users\public\documents\MDMDiagReport.zip"
You can review the logs using this to understand the reason for the failure.