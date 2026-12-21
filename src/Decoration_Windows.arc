/* Windows uses client-side Studio chrome; the native caption is off. */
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
			Return 0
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
