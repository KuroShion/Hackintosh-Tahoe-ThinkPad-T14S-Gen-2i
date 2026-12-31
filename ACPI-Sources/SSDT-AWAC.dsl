/*
 * SSDT-AWAC.dsl
 * ThinkPad T14s Gen 2 (Intel) - macOS Tahoe 26 OpenCore ACPI Table
 * Author: Kuro Shion
 */
DefinitionBlock ("", "SSDT", 2, "T14S2", "AWAC", 0x00000000)
{
    External (STAS, FieldUnitObj)

    Scope (\)
    {
        If (_OSI ("Darwin"))
        {
            STAS = One
        }
    }
}

