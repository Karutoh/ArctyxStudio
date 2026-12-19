/* Windows uses the native caption; Studio chrome still asks these helpers. */
Namespace ehs
{
	Namespace Decoration
	{
		UInt_64 Init()
		{
			Return 0
		}

		UInt_64 ServerSide()
		{
			Return 1
		}

		UInt_64 HasManager()
		{
			Return 0
		}

		Void TryBind(UInt_64 registry, UInt_64 name, UInt_64 iface)
		{
			Return
		}

		Void RequestServer(UInt_64 toplevel)
		{
			Return
		}
	}
}
