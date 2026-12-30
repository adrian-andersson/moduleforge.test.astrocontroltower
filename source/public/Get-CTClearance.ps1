function Get-CTClearance
{
    <#
        .SYNOPSIS
            Decides whether a visitor is cleared to land, from where they're from and what the space weather is.

        .DESCRIPTION
            Refuses a visitor when the Kp index at the launch site is above the highest the landing can accept, or when
            their home planet is restricted. The answer gives every reason, not only the first.

            It takes both facts as parameters and looks nothing up, so the same facts always give the same answer. The
            weather can be piped in, from anything with Site, KpIndex and DaysAhead properties, such as AstroWeather's
            Get-AWForecast.

        .EXAMPLE
            Get-CTClearance -Visitor Zarnak -HomePlanet Nebula-7 -Site Baikonur -KpIndex 1

            #### DESCRIPTION
            Asks whether Zarnak can land at Baikonur in quiet weather.

            #### OUTPUT
            An object with Cleared true, and no Reasons.

        .EXAMPLE
            [PSCustomObject]@{ Site = 'Kourou'; DaysAhead = 0; KpIndex = 7 } | Get-CTClearance -Visitor Zarnak -HomePlanet Nebula-7

            #### DESCRIPTION
            Takes the weather from the pipeline, as a forecast gives it.

            #### OUTPUT
            An object with Cleared false, and one reason: the Kp index of 7 at Kourou.

        .NOTES
            Author: Adrian.Andersson
    #>

    [CmdletBinding()]
    [OutputType([PSCustomObject])]
    PARAM(
        #Who is arriving
        [Parameter(Mandatory)]
        [string]$Visitor,
        #The planet they're from
        [Parameter(Mandatory)]
        [string]$HomePlanet,
        #Where they want to land
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [string]$Site,
        #The Kp index at the site, from 0 to 9
        [Parameter(Mandatory, ValueFromPipelineByPropertyName)]
        [ValidateRange(0, 9)]
        [int]$KpIndex,
        #How many days from now the landing is. 0, the default, for today
        [Parameter(ValueFromPipelineByPropertyName)]
        [ValidateRange(0, 2)]
        [int]$DaysAhead = 0,
        #The highest Kp index the landing can accept. 4 by default, the highest that isn't a storm
        [Parameter()]
        [ValidateRange(0, 9)]
        [int]$MaximumKpIndex = 4,
        #The planets nobody is cleared from. None by default
        [Parameter()]
        [string[]]$RestrictedPlanet
    )
    begin{
        #Return the script name when running verbose, makes it tidier
        write-verbose "===========Executing $($MyInvocation.InvocationName)==========="
    }
    process{
        $reasons = @(
            if($KpIndex -gt $MaximumKpIndex){ "The Kp index at $Site is $KpIndex, above the $MaximumKpIndex this landing can accept" }
            if($HomePlanet -in $RestrictedPlanet){ "$HomePlanet is a restricted planet" }
        )
        [PSCustomObject]@{
            PSTypeName = 'AstroControlTower.Clearance'
            Visitor = $Visitor
            HomePlanet = $HomePlanet
            Site = $Site
            DaysAhead = $DaysAhead
            Cleared = $reasons.Count -eq 0
            Reasons = $reasons
        }
    }
}
