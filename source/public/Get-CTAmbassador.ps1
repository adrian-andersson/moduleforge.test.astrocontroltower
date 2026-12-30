function Get-CTAmbassador
{
    <#
        .SYNOPSIS
            Gets an ambassador who is arriving, with how they introduce themselves.

        .DESCRIPTION
            Gives the ambassador's name, home planet and title, with the introduction AstroCmdletsAZD writes for them.

        .EXAMPLE
            Get-CTAmbassador -Name 'Zarnak' -HomePlanet 'Nebula-7'

            #### DESCRIPTION
            Gets an ambassador with the usual title.

            #### OUTPUT
            One object, with Name, HomePlanet, Title and Introduction.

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
        #Their title. Celestial Diplomat by default
        [Parameter()]
        [string]$Title = 'Celestial Diplomat'
    )
    begin{
        #Return the script name when running verbose, makes it tidier
        write-verbose "===========Executing $($MyInvocation.InvocationName)==========="
    }
    process{
        [PSCustomObject]@{
            PSTypeName = 'AstroControlTower.Ambassador'
            Name = $Name
            HomePlanet = $HomePlanet
            Title = $Title
            #From AstroCmdletsAZD
            Introduction = Get-GalacticAmbassador -Name $Name -HomePlanet $HomePlanet -Title $Title
        }
    }
}
