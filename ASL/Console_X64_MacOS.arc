Extern "/usr/lib/libSystem.B.dylib" UInt_64 write(UInt_64 fd, Char_8 *data, UInt_64 size)
Extern "/usr/lib/libSystem.B.dylib" UInt_64 read(UInt_64 fd, Char_8 *data, UInt_64 size)

Namespace Console
{
	UInt_64 Write(Const Str_8 out)
	{
		Return write(1, out, out.Len())
	}
	
	UInt_64 Write(Const Str_8 *out)
	{
		Return write(1, *out, out->Len())
	}

	UInt_64 Read(Str_8 *in)
	{
		Return read(0, *in, in->Len())
	}
}