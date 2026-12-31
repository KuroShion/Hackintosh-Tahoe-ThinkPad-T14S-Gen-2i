/*
 * SSDT-XOSI.dsl
 * ThinkPad T14s Gen 2 (Intel) - macOS Tahoe 26 OpenCore ACPI Table
 * Author: Kuro Shion
 */
DefinitionBlock ("", "SSDT", 2, "T14S2", "XOSI", 0x00001000)
{
    Method (XOSI, 1, NotSerialized)
    {
        Local0 = Package (0x09)
            {
                "Windows", 
                "Windows 2001", 
                "Windows 2001 SP1", 
                "Windows 2001 SP2", 
                "Windows 2006", 
                "Windows 2009", 
                "Windows 2012", 
                "Windows 2013", 
                "Windows 2015"
            }
        If (_OSI ("Darwin"))
        {
            Return ((Ones != Match (Local0, MEQ, Arg0, MTR, Zero, Zero)))
        }
        Else
        {
            Return (_OSI (Arg0))
        }
    }
}

