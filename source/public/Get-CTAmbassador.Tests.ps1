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
    $functionName = 'Get-CTAmbassador'
    $dependencies = & (Join-Path -Path $projectRoot -ChildPath 'scripts' -AdditionalChildPath 'Get-MFTestDependency.ps1') -SourcePath $sourcePath -Name @(
        "$functionName.ps1"
    )
    $dependencies.ForEach{ . $_ }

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

Describe 'Get-CTAmbassador' {
    It 'Should give who they are, with their introduction' {
        $ambassador = Get-CTAmbassador -Name 'Zarnak' -HomePlanet 'Nebula-7'
        $ambassador.Name | Should -Be 'Zarnak'
        $ambassador.HomePlanet | Should -Be 'Nebula-7'
        $ambassador.Introduction | Should -Be 'I am Zarnak from planet Nebula-7, Celestial Diplomat'
    }

    It 'Should introduce them by the title given' {
        (Get-CTAmbassador -Name 'Zog' -HomePlanet 'Xenon-9' -Title 'Consul').Introduction | Should -Be 'I am Zog from planet Xenon-9, Consul'
    }
}
