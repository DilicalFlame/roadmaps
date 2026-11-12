# Pester 5 tests for @ID@. Run with: Invoke-Pester ./main.Tests.ps1

Describe '@ID@' {
    BeforeAll {
        $script = Join-Path $PSScriptRoot 'main.ps1'
    }

    It 'greets the given name' {
        (& $script -Name 'Ada').Name | Should -Be 'Ada'
    }
}
