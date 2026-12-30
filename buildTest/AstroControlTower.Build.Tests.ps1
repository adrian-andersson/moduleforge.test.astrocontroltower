<#
    Build test: calls the installed module's commands the way another module would.
#>
[Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseDeclaredVarsMoreThanAssignments', '', Justification='PSScriptAnalyzer cannot see Pester BeforeAll scoping')]
param()

BeforeAll{
    Import-Module AstroControlTower -Force -ErrorAction Stop
}

AfterAll{
    Remove-Module AstroControlTower -Force -ErrorAction Ignore
}

Describe 'AstroControlTower, installed' {
    It 'Clears a visitor in quiet weather, and refuses one in a storm' {
        (AstroControlTower\Get-CTClearance -Visitor 'Zarnak' -HomePlanet 'Nebula-7' -Site 'Baikonur' -KpIndex 1).Cleared | Should -BeExactly $true
        (AstroControlTower\Get-CTClearance -Visitor 'Zarnak' -HomePlanet 'Nebula-7' -Site 'Kourou' -KpIndex 7).Cleared | Should -BeExactly $false
    }

    It 'Decides from the real forecast and ambassador, which come from its two private feeds' {
        $landing = AstroControlTower\Request-CTLanding -Name 'Zarnak' -HomePlanet 'Nebula-7' -Site 'Baikonur'
        $landing.Cleared | Should -BeExactly $true
        $landing.Introduction | Should -BeLike '*Zarnak*Nebula-7*'
        (AstroControlTower\Request-CTLanding -Name 'Zarnak' -HomePlanet 'Nebula-7' -Site 'Kourou').Cleared | Should -BeExactly $false
    }
}
