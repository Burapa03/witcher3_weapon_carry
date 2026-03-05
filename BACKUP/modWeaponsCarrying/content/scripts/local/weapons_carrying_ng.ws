quest function CheckForWatcher_WeaponsCarrying() : bool
{
	WeaponsCarrying_LogStuff("Checking Watcher");

	if ( GetInvisibleEnt() )
	{
		return true;
	}
	
	return false;
}
latent quest function createWatcher_WeaponsCarrying()
{
	var watcher 			: W3InvisibleWeapons;
	var sec				: float;
	var path 				: string;

	sec = 0;

	while( !thePlayer )
	{
		Sleep( 0.1 );
		
		sec += 0.1;
	}

	path = "dlc\swordonhip\effects\weaponscarryingwatcher.w2ent";
	
	if ( !GetInvisibleEnt() )
	{
		watcher = (W3InvisibleWeapons)theGame.CreateEntity( (CEntityTemplate) LoadResource( path, true ),
					thePlayer.GetWorldPosition(), thePlayer.GetWorldRotation() );
		watcher.CreateAttachment( thePlayer );
		watcher.AddTag('invisibleweaponschecker');
	}
	
	
	WeaponsCarrying_LogStuff("Creating Wacher, time = " + sec );
}
function WeaponsCarrying_LogStuff( t : string)
{
	Log("WeaponsCarrying - DEBUG: " + t );
}