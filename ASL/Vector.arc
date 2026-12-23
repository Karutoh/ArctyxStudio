Class Vector<T>
{
	Priv UInt_64 size
	Priv T *data
	
	~Vector()
	{
		DelArr data
	}
	
	Vector()
	{
		size = 0
		data = Null
	}
	
	Vector(Const UInt_64 newSize)
	{
		size = newSize
		data = New T[size]
	}
	
	Vector(Const T *in, Const UInt_64 inSize)
	{
		size = inSize
		data = New T[size]
		
		For (UInt_64 i = 0; i < size; ++i)
			data[i] = in[i]
	}
	
	Vector(Const Vector<T> *src)
	{
		size = src->size
		data = New T[size]
		
		For (UInt_64 i = 0; i < size; ++i)
			data[i] = src->data[i]
	}
	
	Vector(Const Vector<T> src)
	{
		size = src.size
		data = New T[size]
		
		For (UInt_64 i = 0; i < size; ++i)
			data[i] = src.data[i]
	}
	
	Vector(Move Vector<T> *src)
	{
		size = src->size
		data = src->data
		
		src->size = 0
		src->data = Null
	}
	
	Void =(Const Vector<T> *src)
	{
		If (this == src)
			Return
		
		DelArr data
		size = src->size
		If (size)
		{
			data = New T[size]
			
			For (UInt_64 i = 0; i < size; ++i)
				data[i] = src->data[i]
		}
		Else
			data = Null
	}
	
	Void =(Const Vector<T> src)
	{
		DelArr data
		size = src.size
		If (size)
		{
			data = New T[size]
			
			For (UInt_64 i = 0; i < size; ++i)
				data[i] = src.data[i]
		}
		Else
			data = Null
	}
	
	Void =(Move Vector<T> *src)
	{
		If (this == src)
			Return
			
		size = src->size
		data = src->data
		
		src->size = 0
		src->data = Null
	}
	
	T *()
	{
		Return data
	}
	
	UInt_64 Size() Const
	{
		Return size
	}
	
	Void Clear()
	{
		DelArr data
		data = Null
		size = 0
	}
	
	Void Erase(UInt_64 at)
	{
		If (at >= size)
			Return
		
		T *oldData = data
		UInt_64 oldSize = size
		
		If (oldSize == 1)
		{
			size = 0
			data = Null
			DelArr oldData
			Return
		}
		
		size = oldSize - 1
		data = New T[size]
		
		UInt_64 w = 0
		For (UInt_64 i = 0; i < oldSize; ++i)
		{
			If (i == at)
				Continue
			data[w] = oldData[i]
			w = w + 1
		}
		
		DelArr oldData
	}
	
	Void Push(T in)
	{
		If (size)
		{
			T *oldData = data
			data = New T[size + 1]
			
			For (UInt_64 i = 0; i < size; ++i)
				data[i] = oldData[i]
			
			DelArr oldData
		}
		Else
		{
			data = New T[1]
		}
		
		data[size] = in
		size = size + 1
	}
	
	Bool, T Pop()
	{
		If (size == 0)
		{
			T empty
			Return False, empty
		}
		
		If (size == 1)
		{
			T last = data[0]
			size = 0
			DelArr data
			data = Null
			
			Return True, last
		}
		
		T *oldData = data
		T last = oldData[size - 1]
		size = size - 1
		data = New T[size]
		
		For (UInt_64 i = 0; i < size; ++i)
			data[i] = oldData[i]
			
		DelArr oldData
			
		Return True, last
	}
}
