param(
    [ValidateSet(3,4)][int]$Lab = 3,
    [string]$Altera = 'D:/laxkzyy/Altera-DE1/13.0sp1',
    [switch]$SkipQsys
)
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
$lab3 = $PSScriptRoot
$folder = if ($Lab -eq 3) { $lab3 } else { Join-Path $lab3 ../lab4 }
$qgen = Join-Path $Altera 'quartus/sopc_builder/bin'
$gcc = Join-Path $Altera 'nios2eds/bin/gnu/H-i686-mingw32/bin'
$quartus = Join-Path $Altera 'quartus/bin64'
Push-Location $folder
try {
    if ($Lab -eq 4) {
        foreach ($file in 'board.qsf', 'board.qpf', 'board.sdc') {
            Copy-Item (Join-Path $lab3 $file) $file -Force
        }
        Add-Content -Encoding ascii board.qsf @(
            '',
            'set_global_assignment -name SYSTEMVERILOG_FILE apb_peripheral.sv',
            'set_global_assignment -name SYSTEMVERILOG_FILE ../lab2/apb_slave.sv'
        )
    }
    $application = if ($Lab -eq 3) { 'traffic.c' } else { 'demo.c' }
    $ccArgs = @('-Os', '-Wall', '-Wextra', '-Werror', '-G0', '-mno-hw-mul', '-mno-hw-div', '-ffreestanding', '-nostdlib',
        '-T', "$lab3/memory.ld", '-Wl,-Map,firmware.map', '-o', 'firmware.elf', "$lab3/start.S", $application)
    & "$gcc/nios2-elf-gcc.exe" @ccArgs
    & "$gcc/nios2-elf-size.exe" firmware.elf
    & "$gcc/nios2-elf-objdump.exe" -d firmware.elf | Set-Content -Encoding ascii firmware.disasm
    & "$gcc/nios2-elf-objcopy.exe" -O binary firmware.elf firmware.bin
    # Altera HEX addresses words, with each record written in MSB-first order.
    $bytes = [IO.File]::ReadAllBytes((Resolve-Path firmware.bin))
    $records = for ($offset = 0; $offset -lt 4096; $offset += 4) {
        $word = for ($i = 3; $i -ge 0; --$i) {
            if ($offset + $i -lt $bytes.Length) { $bytes[$offset + $i] } else { 0 }
        }
        $address = [int]($offset / 4)
        $sum = 4 + ($address -shr 8) + ($address -band 255)
        foreach ($value in $word) { $sum += $value }
        $data = ($word | ForEach-Object { '{0:X2}' -f $_ }) -join ''
        ':04{0:X4}00{1}{2:X2}' -f $address,$data,(-$sum -band 255)
    }
    $records + ':00000001FF' | Set-Content -Encoding ascii firmware.hex
    if (!$SkipQsys) {
        $search = '--search-path=.,$'
        & "$qgen/qsys-script.exe" "--script=$lab3/create_system.tcl" $search *> qsys-create.log
        & "$qgen/qsys-generate.exe" nios_system.qsys --synthesis=VERILOG --simulation=VERILOG $search *> qsys-generate.log
    }
    & "$quartus/quartus_sh.exe" --flow compile board *> compilation.log
    & "$quartus/quartus_cpf.exe" -c -q 1MHz -g 3.3 -n p output_files/board.sof output_files/board.svf *> svf.log
} finally {
    Pop-Location
}
