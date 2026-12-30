function Get-CTWeather
{
    <#
        .SYNOPSIS
            Gets the space weather at a landing site, for one day.

        .DESCRIPTION
            Gives the site's Kp index and its conditions, from AstroWeather's forecast. Its output pipes into
            Get-CTClearance.

            Fails when the site has no forecast, as a landing can't be cleared without one.

        .EXAMPLE
            Get-CTWeather -Site Baikonur

            #### DESCRIPTION
            Gets today's weather at Baikonur.

            #### OUTPUT
            One object: Baikonur, today, with a Kp index of 1, so a Condition of Quiet.

        .EXAMPLE
            Get-CTWeather -Site Kourou -DaysAhead 2 | Get-CTClearance -Visitor 'Zarnak' -HomePlanet 'Nebula-7'

            #### DESCRIPTION
            Decides whether Zarnak can land at Kourou in two days' time.

            #### OUTPUT
            The clearance, with Cleared as true, as the storm has passed by then.

        .NOTES
            Author: Adrian.Andersson
    #>

    [CmdletBinding()]
    [OutputType([PSCustomObject])]
    PARAM(
        #The landing site
        [Parameter(Mandatory, ValueFromPipeline)]
        [string]$Site,
        #How many days from now. 0, the default, for today, up to 2
        [Parameter()]
        [ValidateRange(0, 2)]
        [int]$DaysAhead = 0
    )
    begin{
        #Return the script name when running verbose, makes it tidier
        write-verbose "===========Executing $($MyInvocation.InvocationName)==========="
    }
    process{
        #From AstroWeather. A site it doesn't know stops this, rather than leaving a landing with no weather to decide on
        $forecast = Get-AWForecast -Site $Site -DaysAhead $DaysAhead -ErrorAction Stop
        [PSCustomObject]@{
            PSTypeName = 'AstroControlTower.Weather'
            Site = $forecast.Site
            DaysAhead = $forecast.DaysAhead
            KpIndex = $forecast.KpIndex
            Condition = $forecast.Condition
        }
    }
}
