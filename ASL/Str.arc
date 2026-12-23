Class Str<T>
{
	Priv UInt_64 len
	Priv T *data

	~Str()
	{
		DelArr data
	}

	Str()
	{
		len = 0
		data = New T[1]
		data[0] = 0
	}

	Str(Const T *src)
	{
		len = GetLen(src);
		data = New T[len + 1];

		For (UInt_64 i = 0; i < len + 1; ++i)
			data[i] = src[i]
	}
	
	Str(Const UInt_64 newLen)
	{
		len = newLen
		data = New T[newLen + 1];
	}
	
	Str(Const UInt_64 srcLen, Const T *src)
	{
		len = srcLen;
		data = New T[len + 1];

		For (UInt_64 i = 0; i < len + 1; ++i)
			data[i] = src[i]
	}
	
	Str(Const Str<T> *src)
	{
		len = src->len
		data = New T[len + 1];
		
		For (UInt_64 i = 0; i < len + 1; ++i)
			data[i] = src->data[i]
	}
	
	Str(Move Str<T> *src)
	{
		len = src->len
		data = src->data
		
		src->len = 0
		src->data = Null
	}
	
	Void =(Const Str<T> *src)
	{
		If (this == src)
			Return
		
		DelArr data
		len = src->len
		data = New T[len + 1]
		
		If (src->data)
		{
			For (UInt_64 i = 0; i < len + 1; ++i)
				data[i] = src->data[i]
		}
		Else
			data[0] = 0
	}
	
	Void =(Move Str<T> *src)
	{
		If (this == src)
			Return
		
		DelArr data
		len = src->len
		data = src->data
		
		src->len = 0
		src->data = Null
	}

	UInt_64 Len() Const
	{
		Return len
	}

	T *()
	{
		Return data
	}
	
	Str<T> +(Const T *src) Const
	{
		UInt_64 srcLen = GetLen(src);
		
		Str<T> result
		result.len = len + srcLen
		result.data = New T[result.len + 1];
		
		For (UInt_64 i = 0; i < len; ++i)
			result.data[i] = data[i]
		
		For (UInt_64 i = 0; i < srcLen + 1; ++i)
			result.data[len + i] = src[i]
			
		Return result
	}
	
	Void +=(Const T *src)
	{
		UInt_64 srcLen = GetLen(src);
		
		UInt_64 oldLen = len
		T *oldData = data
		
		len += srcLen
		data = New T[len + 1]
		
		For (UInt_64 i = 0; i < oldLen; ++i)
			data[i] = oldData[i]
			
		For (UInt_64 i = 0; i < srcLen + 1; ++i)
			data[oldLen + i] = src[i]
			
		DelArr oldData
	}

	Static UInt_64 GetLen(Const T *str)
	{
		UInt_64 i = 0
		While (str[i])
			++i
		Return i
	}
}

Str<T> +<T>(Const T* left, Const Str<T> right)
{
	Const UInt_64 leftLen = Str<T>::GetLen(left)
	
	Str<T> result(leftLen + right.Len())
	
	For (UInt_64 i = 0; i < leftLen; ++i)
		result[i] = left[i]
		
	For (UInt_64 i = 0; i < right.Len() + 1; ++i)
		result[i + leftLen] = right[i]
		
	Return result
}

Str<T> +<T>(Const T* left, Const Str<T> *right)
{
	Const UInt_64 leftLen = Str<T>::GetLen(left)
	
	Str<T> result(leftLen + right->Len())
	
	For (UInt_64 i = 0; i < leftLen; ++i)
		result[i] = left[i]
		
	For (UInt_64 i = 0; i < right->Len() + 1; ++i)
		result[i + leftLen] = (*right)[i]
		
	Return result
}

Alias Str_8 = Str<Char_8>