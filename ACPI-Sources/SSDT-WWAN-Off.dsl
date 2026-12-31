/*
 * SSDT-WWAN-Off.dsl
 * ThinkPad T14s Gen 2 (Intel) - macOS Tahoe 26 OpenCore ACPI Table
 * Author: Kuro Shion
 */
DefinitionBlock ("", "SSDT", 2, "T14S2", "WWANOff", 0x00000000)
{
    /*
     * iASL Warning: There was 1 external control method found during
     * disassembly, but only 0 were resolved (1 unresolved). Additional
     * ACPI tables may be required to properly disassemble the code. This
     * resulting disassembler output file may not compile because the
     * disassembler did not know how many arguments to assign to the
     * unresolved methods. Note: SSDTs can be dynamically loaded at
     * runtime and may or may not be available via the host OS.
     *
     * To specify the tables needed to resolve external control method
     * references, the -e option can be used to specify the filenames.
     * Example iASL invocations:
     *     iasl -e ssdt1.aml ssdt2.aml ssdt3.aml -d dsdt.aml
     *     iasl -e dsdt.aml ssdt2.aml -d ssdt1.aml
     *     iasl -e ssdt*.aml -d dsdt.aml
     *
     * In addition, the -fe option can be used to specify a file containing
     * control method external declarations with the associated method
     * argument counts. Each line of the file must be of the form:
     *     External (<method pathname>, MethodObj, <argument count>)
     * Invocation:
     *     iasl -fe refs.txt -d dsdt.aml
     *
     * The following methods were unresolved and many not compile properly
     * because the disassembler had to guess at the number of arguments
     * required for each:
     */
    External (_SB_.PC00.RP01, DeviceObj)
    External (_SB_.PC00.RP01.PXCS, OpRegionObj)
    External (PXCS, MethodObj)    // Warning: Unknown method, guessing 4 arguments

    Scope (\_SB.PC00.RP01)
    {
        Field (PXCS, ByteAcc, NoLock, Preserve)
        {
            Offset (0x50), 
                ,   4, 
            WWLD,   1
        }
    }

    Method (WWOF, 0, Serialized)
    {
        If (_OSI ("Darwin"))
        {
            \_SB.PC00.RP01.WWLD = One
        }
    }

    If (_OSI ("Darwin"))
    {
        Device (WWN1)
        {
            Name (_HID, "WWN10000")  // _HID: Hardware ID
            Method (_STA, 0, NotSerialized)  // _STA: Status
            {
                Return (0x0F)
            }

            Method (_INI, 0, NotSerialized)  // _INI: Initialize
            {
                \WWOF ()
            }
        }
    }
}

