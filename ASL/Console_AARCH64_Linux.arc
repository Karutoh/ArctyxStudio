Namespace Console
{
	UInt_64 Write(Const Str_8 out)
	{
		Return Syscall(64, 1, out, out.Len())
	}
	
	UInt_64 Write(Const Str_8 *out)
	{
		Return Syscall(64, 1, *out, out->Len())
	}

	UInt_64 Read(Str_8 *in)
	{
		Return Syscall(63, 0, *in, in->Len())
	}
}