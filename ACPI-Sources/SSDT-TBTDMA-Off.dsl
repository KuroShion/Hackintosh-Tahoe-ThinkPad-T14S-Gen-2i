/*
 * SSDT-TBTDMA-Off.dsl
 * ThinkPad T14s Gen 2 (Intel) - macOS Tahoe 26 OpenCore ACPI Table
 * Author: Kuro Shion
 */
DefinitionBlock ("", "SSDT", 2, "T14S2", "TDMAOff", 0x00000000)
{
    External (_SB_.PC00.TDM0, DeviceObj)
    External (_SB_.PC00.TDM0.PMST, FieldUnitObj)
    External (_SB_.PC00.TDM0.VDID, FieldUnitObj)
    External (_SB_.PC00.TDM1, DeviceObj)
    External (_SB_.PC00.TDM1.PMST, FieldUnitObj)
    External (_SB_.PC00.TDM1.VDID, FieldUnitObj)

    Method (TDOF, 0, Serialized)
    {
        If (_OSI ("Darwin"))
        {
            If (CondRefOf (\_SB.PC00.TDM0.PMST))
            {
                If ((\_SB.PC00.TDM0.VDID != 0xFFFFFFFF))
                {
                    \_SB.PC00.TDM0.PMST = 0x03
                }
            }

            If (CondRefOf (\_SB.PC00.TDM1.PMST))
            {
                If ((\_SB.PC00.TDM1.VDID != 0xFFFFFFFF))
                {
                    \_SB.PC00.TDM1.PMST = 0x03
                }
            }
        }
    }

    If (_OSI ("Darwin"))
    {
        Device (TDF1)
        {
            Name (_HID, "TDF10000")  // _HID: Hardware ID
            Method (_STA, 0, NotSerialized)  // _STA: Status
            {
                Return (0x0F)
            }

            Method (_INI, 0, NotSerialized)  // _INI: Initialize
            {
                \TDOF ()
            }
        }
    }
}

