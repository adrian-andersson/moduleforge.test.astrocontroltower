function Request-CTLanding
{
    <#
        .SYNOPSIS
            Requests clearance for an ambassador to land at a site.

        .DESCRIPTION
            Looks up the ambassador and the site's weather, then decides whether they're cleared to land. Uses both
            modules this one depends on: AstroCmdletsAZD for who is arriving, and AstroWeather for the weather.

        .EXAMPLE
            Request-CTLanding -Name 'Zarnak' -HomePlanet 'Nebula-7' -Site Kourou

            #### DESCRIPTION
            Requests a landing at Kourou today.

            #### OUTPUT
            One object, with Cleared as false, the storm in Reasons, the weather's Condition, and the ambassador's
            Introduction.

        .NOTES
            Author: Adrian.Andersson
    #>

    [CmdletBinding()]
    [OutputType([PSCustomObject])]
    PARAM(
        #Who is arriving
        [Parameter(Mandatory)]
        [string]$Name,
        #The planet they're from
        [Parameter(Mandatory)]
        [string]$HomePlanet,
        #Where they want to land
        [Parameter(Mandatory)]
        [string]$Site,
        #How many days from now the landing is. 0, the default, for today, up to 2
        [Parameter()]
        [ValidateRange(0, 2)]
        [int]$DaysAhead = 0,
        #The planets nobody is cleared from. None by default
        [Parameter()]
        [string[]]$RestrictedPlanet
    )
    begin{
        #Return the script name when running verbose, makes it tidier
        write-verbose "===========Executing $($MyInvocation.InvocationName)==========="
    }
    process{
        $weather = Get-CTWeather -Site $Site -DaysAhead $DaysAhead
        $ambassador = Get-CTAmbassador -Name $Name -HomePlanet $HomePlanet
        $clearance = $weather | Get-CTClearance -Visitor $ambassador.Name -HomePlanet $ambassador.HomePlanet -RestrictedPlanet $RestrictedPlanet
        [PSCustomObject]@{
            PSTypeName = 'AstroControlTower.Landing'
            Visitor = $ambassador.Name
            Site = $weather.Site
            DaysAhead = $weather.DaysAhead
            Condition = $weather.Condition
            Cleared = $clearance.Cleared
            Reasons = $clearance.Reasons
            Introduction = $ambassador.Introduction
        }
    }
}
