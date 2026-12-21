/* Arctyx Studio sample — build & run from the IDE (Build / Run).
   Requires the Arctyx std tree at CLionProjects/Arctyx/std. */
#include "../../../CLionProjects/Arctyx/std/Console.arc"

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
		Char_8 prefix[] = "Hello, "
		Char_8 suffix[] = "!"
		ehs::Console::Write(prefix, StrLen(prefix))
		If (name != 0)
		{
			If (name[0] != 0)
				ehs::Console::Write(name, StrLen(name))
			Else
			{
				Char_8 anon[] = "Arctyx"
				ehs::Console::Write(anon, StrLen(anon))
			}
		}
		Else
		{
			Char_8 anon2[] = "Arctyx"
			ehs::Console::Write(anon2, StrLen(anon2))
		}
		ehs::Console::WriteLn(suffix, StrLen(suffix))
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
	Char_8 tip[] = "1+...+10 = "
	ehs::Console::Write(tip, Hello::StrLen(tip))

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
	ehs::Console::WriteLn(digits, p)

	Char_8 bye[] = "Edit this file, then Build and Run again."
	ehs::Console::WriteLn(bye, Hello::StrLen(bye))
	Return 0
}
