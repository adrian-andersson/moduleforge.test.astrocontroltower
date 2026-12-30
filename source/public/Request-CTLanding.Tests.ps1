[Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseDeclaredVarsMoreThanAssignments', '', Justification='PSScriptAnalyzer cannot see Pester BeforeAll scoping')]
param()

BeforeAll{
    #Walk up from this test to the project root, so it runs the same from any working directory, wherever the test is
    $projectRoot = $PSScriptRoot
    while(!(Test-Path (Join-Path -Path $projectRoot -ChildPath 'moduleForgeConfig.xml'))){ $projectRoot = Split-Path -Path $projectRoot -Parent; if(!$projectRoot){ throw 'Unable to find moduleForgeConfig.xml above this test' } }
    $sourcePath = Join-Path -Path $projectRoot -ChildPath 'source'
    #Functions that read source/resource use this in place of the built module's folder
    $mockPsScriptRoot = $sourcePath

    #The function under test, and anything it needs, by file name anywhere under source/, loaded in this order.
    #Put the files it depends on before it. Throws if a name is missing or found more than once
    $functionName = 'Request-CTLanding'
    $dependencies = & (Join-Path -Path $projectRoot -ChildPath 'scripts' -AdditionalChildPath 'Get-MFTestDependency.ps1') -SourcePath $sourcePath -Name @(
        'Get-CTAmbassador.ps1'
        'Get-CTClearance.ps1'
        'Get-CTWeather.ps1'
        "$functionName.ps1"
    )
    $dependencies.ForEach{ . $_ }

    #AstroWeather's command, with some of its fixed forecast. A stand-in, so these tests need no private feed. The build
    #test uses the real one
    function Get-AWForecast
    {
        [CmdletBinding()]
        PARAM([string]$Site, [int]$DaysAhead)
        $kpIndex = @{ Baikonur = 1, 3, 4; Kourou = 7, 5, 3 }[$Site]
        if(!$kpIndex){ Write-Error "No forecast for '$Site'"; return }
        [PSCustomObject]@{ Site = $Site; DaysAhead = $DaysAhead; SolarWind = 340; KpIndex = $kpIndex[$DaysAhead]; Condition = if($kpIndex[$DaysAhead] -ge 5){ 'Storm' }else{ 'Quiet' } }
    }

    #AstroCmdletsAZD's command. A stand-in, so these tests need no private feed. The build test uses the real one
    function Get-GalacticAmbassador
    {
        PARAM([string]$Name, [string]$HomePlanet, [string]$Title)
        "I am $Name from planet $HomePlanet, $Title"
    }
}

Describe 'Check Clean Environment' {
    It 'Should have loaded the function from its file, not from an installed module' {
        (Get-Command $functionName).Source | Should -BeNullOrEmpty
    }
}

Describe 'Request-CTLanding' {
    BeforeAll{
        $zarnak = @{ Name = 'Zarnak'; HomePlanet = 'Nebula-7' }
    }

    It 'Should clear a landing in quiet weather, with the introduction and conditions' {
        $landing = Request-CTLanding @zarnak -Site 'Baikonur'
        $landing.Cleared | Should -BeExactly $true
        $landing.Reasons | Should -BeNullOrEmpty
        $landing.Condition | Should -Be 'Quiet'
        $landing.Introduction | Should -BeLike 'I am Zarnak from planet Nebula-7*'
    }

    It 'Should refuse one in a storm, and clear it on the day the storm has passed' {
        $today = Request-CTLanding @zarnak -Site 'Kourou'
        $today.Cleared | Should -BeExactly $false
        $today.Reasons | Should -BeLike 'The Kp index at Kourou is 7*'
        (Request-CTLanding @zarnak -Site 'Kourou' -DaysAhead 2).Cleared | Should -BeExactly $true
    }

    It 'Should refuse one from a restricted planet, whatever the weather' {
        (Request-CTLanding @zarnak -Site 'Baikonur' -RestrictedPlanet 'Nebula-7').Reasons | Should -Be 'Nebula-7 is a restricted planet'
    }
}
