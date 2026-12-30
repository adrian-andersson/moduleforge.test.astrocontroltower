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
    $functionName = 'Get-CTClearance'
    $dependencies = & (Join-Path -Path $projectRoot -ChildPath 'scripts' -AdditionalChildPath 'Get-MFTestDependency.ps1') -SourcePath $sourcePath -Name @(
        "$functionName.ps1"
    )
    $dependencies.ForEach{ . $_ }
}

Describe 'Check Clean Environment' {
    It 'Should have loaded the function from its file, not from an installed module' {
        (Get-Command $functionName).Source | Should -BeNullOrEmpty
    }
}

Describe 'Get-CTClearance' {
    BeforeAll{
        $visitor = @{ Visitor = 'Zarnak'; HomePlanet = 'Nebula-7' }
    }

    It 'Clears a visitor in quiet weather, with no reasons' {
        $result = Get-CTClearance @visitor -Site 'Baikonur' -KpIndex 1
        $result.Cleared | Should -BeExactly $true
        $result.Reasons.Count | Should -Be 0
        $result.Visitor | Should -Be 'Zarnak'
        $result.Site | Should -Be 'Baikonur'
    }

    It 'Refuses a visitor in a storm, naming the site and its Kp index' {
        $result = Get-CTClearance @visitor -Site 'Kourou' -KpIndex 7
        $result.Cleared | Should -BeExactly $false
        $result.Reasons | Should -HaveCount 1
        $result.Reasons[0] | Should -BeLike '*Kourou is 7*'
    }

    It 'Accepts a Kp index of 4 by default, and refuses 5' {
        (Get-CTClearance @visitor -Site 'Mahia' -KpIndex 4).Cleared | Should -BeExactly $true
        (Get-CTClearance @visitor -Site 'Mahia' -KpIndex 5).Cleared | Should -BeExactly $false
    }

    It 'Refuses calmer weather when the landing needs it' {
        (Get-CTClearance @visitor -Site 'Mahia' -KpIndex 4 -MaximumKpIndex 3).Cleared | Should -BeExactly $false
    }

    It 'Refuses a visitor from a restricted planet, and clears one from anywhere else' {
        $refused = Get-CTClearance @visitor -Site 'Baikonur' -KpIndex 1 -RestrictedPlanet 'Omicron-3', 'nebula-7'
        $refused.Cleared | Should -BeExactly $false
        $refused.Reasons | Should -Be 'Nebula-7 is a restricted planet'
        (Get-CTClearance @visitor -Site 'Baikonur' -KpIndex 1 -RestrictedPlanet 'Omicron-3').Cleared | Should -BeExactly $true
    }

    It 'Gives both reasons when the weather and the planet are each against it' {
        $result = Get-CTClearance @visitor -Site 'Kourou' -KpIndex 7 -RestrictedPlanet 'Nebula-7'
        $result.Reasons | Should -HaveCount 2
    }

    It 'Takes forecasts from the pipeline, and answers for each' {
        $forecast = @(
            [PSCustomObject]@{ Site = 'Kourou'; DaysAhead = 0; SolarWind = 700; KpIndex = 7; Condition = 'Storm' }
            [PSCustomObject]@{ Site = 'Kourou'; DaysAhead = 1; SolarWind = 350; KpIndex = 2; Condition = 'Quiet' }
        )
        $result = $forecast | Get-CTClearance @visitor
        $result.DaysAhead | Should -Be @(0, 1)
        $result.Cleared | Should -Be @($false, $true)
    }
}
