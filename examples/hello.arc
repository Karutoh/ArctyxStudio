/* Arctyx Studio sample — build & run from the IDE (Build / Run). */
#include "../../ASL/Str.arc"
#include "../../ASL/Console.arc"

Namespace Hello
{
	UInt_64 StrLen(Char_8 *s)
	{
		UInt_64 n = 0
		While (s[n] != 0)
			++n
		Return n
	}

	Void Greet(Char_8 *name)
	{
		Console::Write("Hello, ")
		If (name != 0)
		{
			If (name[0] != 0)
				Console::Write(name)
			Else
				Console::Write("Arctyx")
		}
		Else
			Console::Write("Arctyx")
		Console::WriteLn("!")
		Return
	}

	UInt_64 SumTo(UInt_64 n)
	{
		UInt_64 i = 0
		UInt_64 sum = 0
		While (i < n)
		{
			++i
			sum = sum + i
		}
		Return sum
	}
}

UInt_8 Main(Const Char_8 *args)
{
	Hello::Greet("world")

	UInt_64 total = Hello::SumTo(10)
	Console::Write("1+...+10 = ")

	/* Print a small decimal without a full formatter. */
	Char_8 digits[8]
	UInt_64 v = total
	UInt_64 p = 0
	If (v == 0)
	{
		digits[0] = 48
		p = 1
	}
	Else
	{
		Char_8 rev[8]
		UInt_64 r = 0
		While (v != 0)
		{
			rev[r] = 48 + (v % 10)
			++r
			v = v / 10
		}
		While (r != 0)
		{
			--r
			digits[p] = rev[r]
			++p
		}
	}
	digits[p] = 0
	Console::WriteLn(digits)

	Console::WriteLn("Edit this file, then Build and Run again.")
	Return 0
}
