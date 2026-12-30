<#
    Never merge this. It installs a module while the build test runs, as a module's code could, so a dry run of Build and
    Release on this branch should fail in the Build test step, naming ImportExcel, though every test passes.
    With Install-Module, as PowerShellGet keeps its own list of repositories, which unregistering PSGallery doesn't change.
#>
Describe 'A module that arrives while the build test runs' {
    It 'installs, as nothing stops it' {
        Install-Module -Name ImportExcel -RequiredVersion 7.8.10 -Repository PSGallery -Scope CurrentUser -Force -ErrorAction Stop
        Get-Module -ListAvailable -Name ImportExcel | Should -Not -BeNullOrEmpty
    }
}
