Namespace Console
{
	UInt_64 WriteLn(Const Str_8 *out)
	{
		Return Write(*out + "\n")
	}

	UInt_64 WriteLn(Const Str_8 out)
	{
		Return Write(out + "\n")
	}
}