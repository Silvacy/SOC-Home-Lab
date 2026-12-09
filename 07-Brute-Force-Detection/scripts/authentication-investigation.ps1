# Windows Authentication Investigation
# Run as Administrator

param(
    [string]$Username = "SOC-TestUser",
    [int]$Hours = 24
)

$StartTime = (Get-Date).AddHours(-$Hours)

$EventTypes = @{
    4624 = "Successful Authentication"
    4625 = "Failed Authentication"
    4740 = "Account Lockout"
}

Write-Host "Authentication Investigation"
Write-Host "Target account: $Username"
Write-Host "Investigation start: $StartTime"

foreach ($EventID in @(4625, 4624, 4740)) {

    Write-Host "`n--- $($EventTypes[$EventID]) ---"

    try {
        $Events = Get-WinEvent -FilterHashtable @{
            LogName   = "Security"
            Id        = $EventID
            StartTime = $StartTime
        } -ErrorAction Stop
    }
    catch {
        if ($_.FullyQualifiedErrorId -like "NoMatchingEventsFound*") {
            Write-Host "No matching events found."
        }
        else {
            Write-Warning $_.Exception.Message
        }
        continue
    }

    $Results = @(
        foreach ($Event in $Events) {

            [xml]$Xml = $Event.ToXml()
            $Data = @{}

            foreach ($Field in $Xml.Event.EventData.Data) {
                $Data[[string]$Field.Name] = $Field.InnerText
            }

            if ($Data["TargetUserName"] -eq $Username) {

                [PSCustomObject]@{
                    TimeCreated = $Event.TimeCreated
                    EventID     = $Event.Id
                    RecordID    = $Event.RecordId
                    Username    = $Data["TargetUserName"]
                    SourceIP    = $Data["IpAddress"]
                    LogonType   = $Data["LogonType"]
                    Status      = $Data["Status"]
                    SubStatus   = $Data["SubStatus"]
                }
            }
        }
    )

    if ($Results.Count -gt 0) {
        $Results |
            Sort-Object TimeCreated |
            Format-Table -AutoSize

        Write-Host "Total matching events: $($Results.Count)"
    }
    else {
        Write-Host "No matching events for $Username."
    }
}
