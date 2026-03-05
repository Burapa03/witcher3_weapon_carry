quest function CheckForMagicSpellsSpawner() : bool
{
	Log("Spells: checking spawner");
	Log("Spells: game version = " + theGame.GetApplicationVersion() );

	if ( GetMagicSpellsSpawner() )
	{
		return true;
	}
	
	return false;
}

function GetMagicSpellsSpawner() : W3MagicSpawner
{
	var spawner 			 : W3MagicSpawner;
	
	spawner = (W3MagicSpawner)theGame.GetEntityByTag( 'magicspawner' );
	return spawner;
}

latent quest function CreateMagicSpellsSpawner()
{
	var ent 				: CEntity;
	var sec				: float;

	sec = 0;

	while( !thePlayer )
	{
		Sleep( 0.1 );
		
		sec += 0.1;
	}

	
	if ( !GetMagicSpellsSpawner() )
	{
		ent = (CEntity)theGame.CreateEntity( (CEntityTemplate)LoadResource( "dlc\magicspellsrev\data\vigil_spawner.w2ent", true ), thePlayer.GetWorldPosition() );
		//theGame.witcherLog.AddMessage( "mensch_sneaking_spawner" );
	}
	
	
	Log("Spells: creating spawner");
}




quest function SpellsQuestFunction_0() 
{
	Log("Spells: SpellsQuestFunction_0");
}
quest function SpellsQuestFunction_1() 
{

	Log("Spells: SpellsQuestFunction_1");
}

/*
class Spells_InventoryListener extends IInventoryScriptedListener
{
	event OnInventoryScriptedEvent( eventType : EInventoryEventType, itemId : SItemUniqueId, quantity : int, fromAssociatedInventory : bool )
	{
		Log("Spells: Spells_InventoryListener: " + eventType );
	}
}
*/
class Spells_InventoryListener extends IGlobalEventScriptedListener
{
	
	event OnGlobalEventName( eventCategory : EGlobalEventCategory, eventType : EGlobalEventType, eventParam : name )
	{
		Log("Spells: Spells_InventoryListener: OnGlobalEventName: eventCategory = " + GetScriptedEventCategory ( eventCategory ) + ", eventType = " + eventType + ", eventParam = " + eventParam );
		GetMagicSpellsSpawner().AddTimer('itemEquipping', 0.1 );
	}
}


statemachine class W3MagicSpawner extends CEntity
{
	var invListener			: Spells_InventoryListener;
	var inventory 				: CInventoryComponent;
	var gVersion 				: string;
	var gameVersion 			: float;
	var fillingStates			: bool;
	var vladMenuString		: string;



	event OnSpawned( spawnData : SEntitySpawnData )
	{
		invListener = new Spells_InventoryListener in this;
		//inventory = thePlayer.GetInventory();
		//inventory.AddListener( invListener );
		theGame.GetGlobalEventsManager().AddListener( GEC_ScriptsCustom1, invListener );
		theGame.GetGlobalEventsManager().AddListener( GEC_ScriptsCustom8, invListener );
		
		CreateAttachment( thePlayer );	
		
		Log("Spells: W3MagicSpawner spawned");
		
		gVersion 		= theGame.GetApplicationVersion();
		gameVersion 	= StringToFloat( StrAfterFirst ( gVersion, " " ) );
		Log("Spells: W3MagicSpawner: Game Version = " + gameVersion );
		Log("Spells: W3MagicSpawner: Game is OLD = " + Spells_OldGame() );
		
		GotoState('watching_magic');
	}
	
}
state watching_magic in W3MagicSpawner
{
	var spell_name, spell_name2 : name; var signskill:ESkill; var alternate:bool; var act_signtype:ESignType; var alt:int; var state_n:name; var sign_hack : string; var stam_hack : bool;

	var i 							: int;
	var tempQuickItem				: name;
	var debugText 					: string;
	var itemId						: SItemUniqueId;
	
	
	var vigil 						: W3MagicVigil;
	var dreamer					: W3MagicDreamer;
	var combat						: W3MagicCombat;
			
	var quickItem					: name;
	var prevQuickItem				: name;
	
	var quickslotSpawner			: SpellsQuickslotSpawner;
	var qsTemp						: CEntityTemplate;
	var qsArray 					: array<name>;
	
	timer function itemEquipping( dt : float, id : int )
	{
		Log("Spells: W3MagicSpawner: itemEquipping timer ");
		itemsWereChanged();
	}

	event OnEnterState( prevStateName : name )
	{
		quickItem = '';
	
		watching_process();
	}
	
	entry function watching_process()
	{
		var t 		: float;
	
		while( !GetWitcherPlayer() )
		{
			t += 0.0001;
			Sleep( 0.0001 );
		}
		Log("Spells: W3MagicSpawner: GetWitcherPlayer, time = " + t );
		t = 0;
		
		while( !thePlayer.GetInventory() )
		{
			t += 0.0001;
			Sleep( 0.0001 );
		}
		Log("Spells: W3MagicSpawner: thePlayer.GetInventory(), time = " + t );
	
		qsTemp = (CEntityTemplate)LoadResourceAsync( "dlc\magicspellsrev\data\spells_quickslot_spawner.w2ent", true );
	
		main_check();
	
		check_items();
		
		Sleep( 0.1 );
		
		while( true )
		{
			main_check();
			
		
			Sleep( 0.1 );
		}
	}
	
	function main_check()
	{	
		if ( GetWitcherPlayer() )
		{
			if ( !GetMagicVigil() )
			{
				vigil = (W3MagicVigil)theGame.CreateEntity( (CEntityTemplate) LoadResource( "dlc\magicspellsrev\data\vigil.w2ent",true ),
							thePlayer.GetWorldPosition(), thePlayer.GetWorldRotation() );
				vigil.CreateAttachment( thePlayer );
				vigil.AddTag('W3MagicVigil');
				
				//theGame.witcherLog.AddMessage("VIGIL'S GONE!!!   "  );
			}
			if ( !GetMagicDreamer() )
			{
				dreamer = (W3MagicDreamer)theGame.CreateEntity( (CEntityTemplate) LoadResource( "dlc\magicspellsrev\data\vigil_dreamer.w2ent",true ),
							thePlayer.GetWorldPosition(), thePlayer.GetWorldRotation() );
				dreamer.CreateAttachment( thePlayer );
				dreamer.AddTag('W3MagicDreamer');
			}
			if ( !GetMagicAddCombat() )
			{
				combat = (W3MagicCombat)theGame.CreateEntity( (CEntityTemplate) LoadResource( "dlc\magicspellsrev\data\vigil_combat.w2ent",true ),
							thePlayer.GetWorldPosition(), thePlayer.GetWorldRotation() );
				combat.CreateAttachment( thePlayer );
				combat.AddTag('W3MagicCombat');
			}
		}
	}
	
	function itemsWereChanged()
	{
		check_items();
	}
	
	function check_items()
	{
		var vigilItem 		: name;
		var updateItem		: bool;
		var voidBook		: bool;
		
		parent.fillingStates = true;
		
		voidBook = false; 
	
		updateItem = false;
				
		qsArray.Clear();		
		
		vigilItem = GetMagicVigil().magic_item_quickslot_name;
		if ( !is_magic_item_quickslot_( vigilItem ) || !GetWitcherPlayer().IsItemEquippedByName( vigilItem ) )
		{
			updateItem = true;
		}
		
		GetWitcherPlayer().GetItemEquippedOnSlot( EES_Quickslot1, itemId );
		tempQuickItem = thePlayer.inv.GetItemName( itemId );
		if ( is_magic_item_quickslot_( tempQuickItem ) )
		{
			if ( updateItem )
			{
				Log("Spells: W3MagicSpawner: Current Vigil QS Item = " + vigilItem );
				GetMagicVigil().set_magic_item_quickslot_name( tempQuickItem );
				Log("Spells: W3MagicSpawner: NEW Vigil QS Item = " + tempQuickItem );
			}
		
			Log("Spells: W3MagicSpawner: QS item quickslot1 = " + tempQuickItem );
			quickItem = tempQuickItem;
			fillStatesArray();
			
			if ( quickItem == 'safe_tome' )
			{
				voidBook = true;
			}
		}
		
		vigilItem = GetMagicVigil().magic_item_quickslot_name;
		
		GetWitcherPlayer().GetItemEquippedOnSlot( EES_Quickslot2, itemId );
		tempQuickItem = thePlayer.inv.GetItemName( itemId );
		if ( is_magic_item_quickslot_( tempQuickItem ) )
		{
			if ( updateItem )
			{
				Log("Spells: W3MagicSpawner: Current Vigil QS Item = " + vigilItem );
				GetMagicVigil().set_magic_item_quickslot_name( tempQuickItem );
				Log("Spells: W3MagicSpawner: NEW Vigil QS Item = " + tempQuickItem );
			}
			
			Log("Spells: W3MagicSpawner: QS item quickslot2 = " + tempQuickItem );
			quickItem = tempQuickItem;
			fillStatesArray();
			
			if ( quickItem == 'safe_tome' )
			{
				voidBook = true;
			}
		}
		
		tempQuickItem = get_magic_item_trophy();
		if ( tempQuickItem != 'empty' )
		{
			Log("Spells: W3MagicSpawner: Trophy item = " + tempQuickItem );
			quickItem = tempQuickItem;
			fillStatesTrophyArray();
		}
		if ( voidBook )
		{
			Log("Spells: W3MagicSpawner: VOID Trophy " );
			quickItem = tempQuickItem;
			fillStatesTrophyArray();
		}
		
		
		if ( !getQSSpawner() ) 
		{ 
			Log("Spells: W3MagicSpawner: creating getQSSpawner" );
			
			quickslotSpawner = (SpellsQuickslotSpawner)theGame.CreateEntity( qsTemp, thePlayer.GetWorldPosition(), thePlayer.GetWorldRotation() );
			quickslotSpawner.CreateAttachment( thePlayer );
		}
		if ( qsArray.Size() > 0 )
		{
			quickslotSpawner.OnSetArray( qsArray );
		}
		if ( thePlayer.GetInventory().HasItem('spelltome_doll') || GetWitcherPlayer().GetHorseManager().IsItemEquippedByName('spelltome_doll') )
		{
			quickslotSpawner.OnSetArray( qsArray );
		}
		
		parent.fillingStates = false;
	}
	
	function fillStatesArray()
	{
		//Log("Spells: W3MagicSpawner: fillStatesArray: quickItem = " + quickItem );
	
		Spells_get_spell_info( quickItem, spell_name, signskill, alternate, act_signtype, alt, state_n, "Yrden", true );
		//Spells_get_spell_info_general (ST_Aard, quickItem, spell_name, signskill, alternate, act_signtype, alt, state_n, sign_hack, stam_hack );
		Log("SPELLS: " + "POCKET--------------------------------- " );
		Log("SPELLS: " + "Yrden spell_name = " + spell_name );
		Log("SPELLS: " + "state_name = " + state_n );
		debugText += "<br/>";
		ArrayOfNamesPushBackUnique( qsArray, state_n );
		
		Spells_get_spell_info( quickItem, spell_name, signskill, alternate, act_signtype, alt, state_n, "Quen", true );
		//Spells_get_spell_info_general (ST_Aard, quickItem, spell_name, signskill, alternate, act_signtype, alt, state_n, sign_hack, stam_hack );
		Log("SPELLS: " + "POCKET--------------------------------- " );
		Log("SPELLS: " + "Quen spell_name = " + spell_name );
		Log("SPELLS: " + "state_name = " + state_n );
		debugText += "<br/>";
		ArrayOfNamesPushBackUnique( qsArray, state_n );
	
		Spells_get_spell_info( quickItem, spell_name, signskill, alternate, act_signtype, alt, state_n, "Igni", true );
		//Spells_get_spell_info_general (ST_Aard, quickItem, spell_name, signskill, alternate, act_signtype, alt, state_n, sign_hack, stam_hack );
		Log("SPELLS: " + "POCKET--------------------------------- " );
		Log("SPELLS: " + "Igni spell_name = " + spell_name );
		Log("SPELLS: " + "state_name = " + state_n );
		debugText += "<br/>";
		ArrayOfNamesPushBackUnique( qsArray, state_n );
	
		Spells_get_spell_info( quickItem, spell_name, signskill, alternate, act_signtype, alt, state_n, "Axii", true );
		//Spells_get_spell_info_general (ST_Aard, quickItem, spell_name, signskill, alternate, act_signtype, alt, state_n, sign_hack, stam_hack );
		Log("SPELLS: " + "POCKET--------------------------------- " );
		Log("SPELLS: " + "Axii spell_name = " + spell_name );
		Log("SPELLS: " + "state_name = " + state_n );
		debugText += "<br/>";
		ArrayOfNamesPushBackUnique( qsArray, state_n );
	
		Spells_get_spell_info( quickItem, spell_name, signskill, alternate, act_signtype, alt, state_n, "Aard", true );
		//Spells_get_spell_info_general (ST_Aard, quickItem, spell_name, signskill, alternate, act_signtype, alt, state_n, sign_hack, stam_hack );
		Log("SPELLS: " + "POCKET--------------------------------- " );
		Log("SPELLS: " + "Aard spell_name = " + spell_name );
		Log("SPELLS: " + "state_name = " + state_n );
		debugText += "<br/>";
		ArrayOfNamesPushBackUnique( qsArray, state_n );
	}
	
	function fillStatesTrophyArray()
	{
		//Log("Spells: W3MagicSpawner: fillStatesArray: quickItem = " + quickItem );
	
		Spells_get_spell_info_trophy( quickItem, spell_name, signskill, alternate, act_signtype, alt, state_n, "Yrden", true );
		//Spells_get_spell_info_general (ST_Aard, quickItem, spell_name, signskill, alternate, act_signtype, alt, state_n, sign_hack, stam_hack );
		Log("SPELLS: " + "TROPHY--------------------------------- " );
		Log("SPELLS: " + "Yrden spell_name = " + spell_name );
		Log("SPELLS: " + "state_name = " + state_n );
		debugText += "<br/>";
		ArrayOfNamesPushBackUnique( qsArray, state_n );
		
		Spells_get_spell_info_trophy( quickItem, spell_name, signskill, alternate, act_signtype, alt, state_n, "Quen", true );
		//Spells_get_spell_info_general (ST_Aard, quickItem, spell_name, signskill, alternate, act_signtype, alt, state_n, sign_hack, stam_hack );
		Log("SPELLS: " + "TROPHY--------------------------------- " );
		Log("SPELLS: " + "Quen spell_name = " + spell_name );
		Log("SPELLS: " + "state_name = " + state_n );
		debugText += "<br/>";
		ArrayOfNamesPushBackUnique( qsArray, state_n );
	
		Spells_get_spell_info_trophy( quickItem, spell_name, signskill, alternate, act_signtype, alt, state_n, "Igni", true );
		//Spells_get_spell_info_general (ST_Aard, quickItem, spell_name, signskill, alternate, act_signtype, alt, state_n, sign_hack, stam_hack );
		Log("SPELLS: " + "TROPHY--------------------------------- " );
		Log("SPELLS: " + "Igni spell_name = " + spell_name );
		Log("SPELLS: " + "state_name = " + state_n );
		debugText += "<br/>";
		ArrayOfNamesPushBackUnique( qsArray, state_n );
	
		Spells_get_spell_info_trophy( quickItem, spell_name, signskill, alternate, act_signtype, alt, state_n, "Axii", true );
		//Spells_get_spell_info_general (ST_Aard, quickItem, spell_name, signskill, alternate, act_signtype, alt, state_n, sign_hack, stam_hack );
		Log("SPELLS: " + "TROPHY--------------------------------- " );
		Log("SPELLS: " + "Axii spell_name = " + spell_name );
		Log("SPELLS: " + "state_name = " + state_n );
		debugText += "<br/>";
		ArrayOfNamesPushBackUnique( qsArray, state_n );
	
		Spells_get_spell_info_trophy( quickItem, spell_name, signskill, alternate, act_signtype, alt, state_n, "Aard", true );
		//Spells_get_spell_info_general (ST_Aard, quickItem, spell_name, signskill, alternate, act_signtype, alt, state_n, sign_hack, stam_hack );
		Log("SPELLS: " + "TROPHY--------------------------------- " );
		Log("SPELLS: " + "Aard spell_name = " + spell_name );
		Log("SPELLS: " + "state_name = " + state_n );
		debugText += "<br/>";
		ArrayOfNamesPushBackUnique( qsArray, state_n );
	}
}









function getQSSpawner() : SpellsQuickslotSpawner
{
	var spawner 	: SpellsQuickslotSpawner;
	
	spawner = (SpellsQuickslotSpawner)theGame.GetEntityByTag( 'SpellsQuickslotSpawner' );
	return spawner;
}

statemachine class SpellsQuickslotSpawner extends CEntity
{
	var i 				: int;

	var ents			: array<CEntity>;
	
	var soundsArray	: array<string>;
	var resources 		: array<CEntityTemplate>;
	
	var FireGnosisSpells							: FireGnosisSpellsSpawner				;	
	var EnergySpells				                : EnergySpellsSpawner          			;  
	var ScrollofBeauty				            : ScrollofBeautySpawner          		;	  
	var Transference				                : TransferenceSpawner          			;  
	var GreatSwampSpells				            : GreatSwampSpellsSpawner          		;	  
	var TomeOfCarrying				            : TomeOfCarryingSpawner          		;	  
	var PermafrostSpells				            : PermafrostSpellsSpawner          		;	  
	var ForestWitchSpells				            : ForestWitchSpellsSpawner          		;	  
	var IceEntitySpells				            : IceEntitySpellsSpawner          		;	  
	var RockWatcherSpells				            : RockWatcherSpellsSpawner          		;	  
	var GraveWardenSpells				            : GraveWardenSpellsSpawner          		;	  
	var FireEntitySpells				            : FireEntitySpellsSpawner          		;	  
	var BlackFireSpells				            : BlackFireSpellsSpawner          		;	  
	var WinterSoulsSpells				            : WinterSoulsSpellsSpawner          		;	  
	var QulegPyromancy				            : QulegPyromancySpawner          		;	  
	var EyeOfTheStorm				                : EyeOfTheStormSpawner          			;	  
	var AssassinSpells				            : AssassinSpellsSpawner          		;	  
	var BloodMoonSpells				            : BloodMoonSpellsSpawner          		;	  
	var MeteorFire				                    : MeteorFireSpawner          				;	  
	var MeteorFrostSpells				            : W3MeteorFrostSpellsSpawner        		;	  
	var OldGodsSpells				                : OldGodsSpellsSpawner          			;	  
	var IceBlast				                    : IceBlastSpawner          				;	  
	var ClearHorizonSpell				            : ClearHorizonSpellSpawner          		;	  
	var SwordRingSpells				            : SwordRingSpellsSpawner          		;
	var CommonSpells				            	: CommonSpellsSpawner          			;
	var AddCombat									: AddCombatSpawner						;
	var manAim										: manAimSpawner							;
	var Swordless									: SwordlessSpawner						;
	
	event OnSpawned( spawnData : SEntitySpawnData )
	{
	
		CreateAttachment( thePlayer );	
		
		Log("Spells: SpellsQuickslotSpawner spawned");
		
		GotoState('SpellsQuickslotSpawner_state');
	}
	
	event OnSetArray( arr : array<name> ){}
	
	function toDestroy()
	{
		/*
		Log("Spells: SpellsQuickslotSpawner: templates size = " + resources.Size() );
		for( i = 0; i < resources.Size(); i += 1 )
		{
			delete resources[i];
		}
		
		DestroyAfter( 0.001 );
		*/
		Destroy();
	}
	
	function test()
	{
		Log("Spells: SpellsQuickslotSpawner: STRESS TEST SPAWN" );
		Log("Spells: SpellsQuickslotSpawner: -------------------------------------" );
		if ( !CommonSpells )
		{
			Log("Spells: SpellsQuickslotSpawner: creating CommonSpells" );
			CommonSpells = new CommonSpellsSpawner in this;
			CommonSpells.init();
		}
		else if ( !spells_checkRes( CommonSpells.resources, (string)CommonSpells ) )
		{
			Log("Spells: SpellsQuickslotSpawner: " + CommonSpells + " is Inconsistent" );
			delete CommonSpells;
			CommonSpells = new CommonSpellsSpawner in this;
			CommonSpells.init();
		}

		if ( !manAim )
		{
			Log("Spells: SpellsQuickslotSpawner: creating manAim" );
			manAim = new manAimSpawner in this;
			manAim.init();
		}
		else if ( !spells_checkRes( manAim.resources, (string)manAim ) )
		{
			Log("Spells: SpellsQuickslotSpawner: " + manAim + " is Inconsistent" );
			delete manAim;
			manAim = new manAimSpawner in this;
			manAim.init();
		}

		if ( !Swordless )
		{
			Log("Spells: SpellsQuickslotSpawner: creating Swordless" );
			Swordless = new SwordlessSpawner in this;
			Swordless.init();
		}
		else if ( !spells_checkRes( Swordless.resources, (string)Swordless ) )
		{
			Log("Spells: SpellsQuickslotSpawner: " + Swordless + " is Inconsistent" );
			delete Swordless;
			Swordless = new SwordlessSpawner in this;
			Swordless.init();
		}


		if ( !FireGnosisSpells )
		{
			Log("Spells: SpellsQuickslotSpawner: creating FireGnosisSpells"  );
			FireGnosisSpells = new FireGnosisSpellsSpawner in this;
			FireGnosisSpells.init();
		}
		else if ( !spells_checkRes( FireGnosisSpells.resources, (string)FireGnosisSpells ) )
		{
			Log("Spells: SpellsQuickslotSpawner: " + FireGnosisSpells + " is Inconsistent" );
			delete FireGnosisSpells;
			FireGnosisSpells = new FireGnosisSpellsSpawner in this;
			FireGnosisSpells.init();
		}

		if ( !EnergySpells )
		{
			Log("Spells: SpellsQuickslotSpawner: creating EnergySpells"  );
			EnergySpells = new EnergySpellsSpawner in this;
			EnergySpells.init();
		}
		else if ( !spells_checkRes( EnergySpells.resources, (string)EnergySpells ) )
		{
			Log("Spells: SpellsQuickslotSpawner: " + EnergySpells + " is Inconsistent" );
			delete EnergySpells;
			EnergySpells = new EnergySpellsSpawner in this;
			EnergySpells.init();
		}

		if ( !ScrollofBeauty )
		{
			Log("Spells: SpellsQuickslotSpawner: creating ScrollofBeauty"  );
			ScrollofBeauty = new ScrollofBeautySpawner in this;
			ScrollofBeauty.init();
		}
		else if ( !spells_checkRes( ScrollofBeauty.resources, (string)ScrollofBeauty ) )
		{
			Log("Spells: SpellsQuickslotSpawner: " + ScrollofBeauty + " is Inconsistent" );
			delete ScrollofBeauty;
			ScrollofBeauty = new ScrollofBeautySpawner in this;
			ScrollofBeauty.init();
		}

		if ( !Transference )
		{
			Log("Spells: SpellsQuickslotSpawner: creating Transference" );
			Transference = new TransferenceSpawner in this;
			Transference.init();
		}
		else if ( !spells_checkRes( Transference.resources, (string)Transference ) )
		{
			Log("Spells: SpellsQuickslotSpawner: " + Transference + " is Inconsistent" );
			delete Transference;
			Transference = new TransferenceSpawner in this;
			Transference.init();
		}

		if ( !AddCombat )
		{
			Log("Spells: SpellsQuickslotSpawner: creating AddCombat"  );
			AddCombat = new AddCombatSpawner in this;
			AddCombat.init();
		}
		else if ( !spells_checkRes( AddCombat.resources, (string)AddCombat ) )
		{
			Log("Spells: SpellsQuickslotSpawner: " + AddCombat + " is Inconsistent" );
			delete AddCombat;
			AddCombat = new AddCombatSpawner in this;
			AddCombat.init();
		}

		if ( !GreatSwampSpells )
		{
			Log("Spells: SpellsQuickslotSpawner: creating GreatSwampSpells" );
			GreatSwampSpells = new GreatSwampSpellsSpawner in this;
			GreatSwampSpells.init();
		}
		else if ( !spells_checkRes( GreatSwampSpells.resources, (string)GreatSwampSpells ) )
		{
			Log("Spells: SpellsQuickslotSpawner: " + GreatSwampSpells + " is Inconsistent" );
			delete GreatSwampSpells;
			GreatSwampSpells = new GreatSwampSpellsSpawner in this;
			GreatSwampSpells.init();
		}

		if ( !TomeOfCarrying )
		{
			Log("Spells: SpellsQuickslotSpawner: creating TomeOfCarrying"  );
			TomeOfCarrying = new TomeOfCarryingSpawner in this;
			TomeOfCarrying.init();
		}
		else if ( !spells_checkRes( TomeOfCarrying.resources, (string)TomeOfCarrying ) )
		{
			Log("Spells: SpellsQuickslotSpawner: " + TomeOfCarrying + " is Inconsistent" );
			delete TomeOfCarrying;
			TomeOfCarrying = new TomeOfCarryingSpawner in this;
			TomeOfCarrying.init();
		}

		if ( !PermafrostSpells )
		{
			Log("Spells: SpellsQuickslotSpawner: creating PermafrostSpells" );
			PermafrostSpells = new PermafrostSpellsSpawner in this;
			PermafrostSpells.init();
		}
		else if ( !spells_checkRes( PermafrostSpells.resources, (string)PermafrostSpells ) )
		{
			Log("Spells: SpellsQuickslotSpawner: " + PermafrostSpells + " is Inconsistent" );
			delete PermafrostSpells;
			PermafrostSpells = new PermafrostSpellsSpawner in this;
			PermafrostSpells.init();
		}

		if ( !ForestWitchSpells )
		{
			Log("Spells: SpellsQuickslotSpawner: creating ForestWitchSpells" );
			ForestWitchSpells = new ForestWitchSpellsSpawner in this;
			ForestWitchSpells.init();
		}
		else if ( !spells_checkRes( ForestWitchSpells.resources, (string)ForestWitchSpells ) )
		{
			Log("Spells: SpellsQuickslotSpawner: " + ForestWitchSpells + " is Inconsistent" );
			delete ForestWitchSpells;
			ForestWitchSpells = new ForestWitchSpellsSpawner in this;
			ForestWitchSpells.init();
		}

		if ( !IceEntitySpells )
		{
			Log("Spells: SpellsQuickslotSpawner: creating IceEntitySpells"  );
			IceEntitySpells = new IceEntitySpellsSpawner in this;
			IceEntitySpells.init();
		}
		else if ( !spells_checkRes( IceEntitySpells.resources, (string)IceEntitySpells ) )
		{
			Log("Spells: SpellsQuickslotSpawner: " + IceEntitySpells + " is Inconsistent" );
			delete IceEntitySpells;
			IceEntitySpells = new IceEntitySpellsSpawner in this;
			IceEntitySpells.init();
		}

		if ( !RockWatcherSpells )
		{
			Log("Spells: SpellsQuickslotSpawner: creating RockWatcherSpells"  );
			RockWatcherSpells = new RockWatcherSpellsSpawner in this;
			RockWatcherSpells.init();
		}
		else if ( !spells_checkRes( RockWatcherSpells.resources, (string)RockWatcherSpells ) )
		{
			Log("Spells: SpellsQuickslotSpawner: " + RockWatcherSpells + " is Inconsistent" );
			delete RockWatcherSpells;
			RockWatcherSpells = new RockWatcherSpellsSpawner in this;
			RockWatcherSpells.init();
		}

		if ( !GraveWardenSpells )
		{
			Log("Spells: SpellsQuickslotSpawner: creating GraveWardenSpells"  );
			GraveWardenSpells = new GraveWardenSpellsSpawner in this;
			GraveWardenSpells.init();
		}
		else if ( !spells_checkRes( GraveWardenSpells.resources, (string)GraveWardenSpells ) )
		{
			Log("Spells: SpellsQuickslotSpawner: " + GraveWardenSpells + " is Inconsistent" );
			delete GraveWardenSpells;
			GraveWardenSpells = new GraveWardenSpellsSpawner in this;
			GraveWardenSpells.init();
		}

		if ( !FireEntitySpells )
		{
			Log("Spells: SpellsQuickslotSpawner: creating FireEntitySpells"  );
			FireEntitySpells = new FireEntitySpellsSpawner in this;
			FireEntitySpells.init();
		}
		else if ( !spells_checkRes( FireEntitySpells.resources, (string)FireEntitySpells ) )
		{
			Log("Spells: SpellsQuickslotSpawner: " + FireEntitySpells + " is Inconsistent" );
			delete FireEntitySpells;
			FireEntitySpells = new FireEntitySpellsSpawner in this;
			FireEntitySpells.init();
		}

		if ( !BlackFireSpells )
		{
			Log("Spells: SpellsQuickslotSpawner: creating BlackFireSpells" );
			BlackFireSpells = new BlackFireSpellsSpawner in this;
			BlackFireSpells.init();
		}
		else if ( !spells_checkRes( BlackFireSpells.resources, (string)BlackFireSpells ) )
		{
			Log("Spells: SpellsQuickslotSpawner: " + BlackFireSpells + " is Inconsistent" );
			delete BlackFireSpells;
			BlackFireSpells = new BlackFireSpellsSpawner in this;
			BlackFireSpells.init();
		}

		if ( !WinterSoulsSpells )
		{
			Log("Spells: SpellsQuickslotSpawner: creating WinterSoulsSpells"  );
			WinterSoulsSpells = new WinterSoulsSpellsSpawner in this;
			WinterSoulsSpells.init();
		}
		else if ( !spells_checkRes( WinterSoulsSpells.resources, (string)WinterSoulsSpells ) )
		{
			Log("Spells: SpellsQuickslotSpawner: " + WinterSoulsSpells + " is Inconsistent" );
			delete WinterSoulsSpells;
			WinterSoulsSpells = new WinterSoulsSpellsSpawner in this;
			WinterSoulsSpells.init();
		}

		if ( !QulegPyromancy )
		{
			Log("Spells: SpellsQuickslotSpawner: creating QulegPyromancy"  );
			QulegPyromancy = new QulegPyromancySpawner in this;
			QulegPyromancy.init();
		}
		else if ( !spells_checkRes( QulegPyromancy.resources, (string)QulegPyromancy ) )
		{
			Log("Spells: SpellsQuickslotSpawner: " + QulegPyromancy + " is Inconsistent" );
			delete QulegPyromancy;
			QulegPyromancy = new QulegPyromancySpawner in this;
			QulegPyromancy.init();
		}

		if ( !EyeOfTheStorm )
		{
			Log("Spells: SpellsQuickslotSpawner: creating EyeOfTheStorm"  );
			EyeOfTheStorm = new EyeOfTheStormSpawner in this;
			EyeOfTheStorm.init();
		}
		else if ( !spells_checkRes( EyeOfTheStorm.resources, (string)EyeOfTheStorm ) )
		{
			Log("Spells: SpellsQuickslotSpawner: " + EyeOfTheStorm + " is Inconsistent" );
			delete EyeOfTheStorm;
			EyeOfTheStorm = new EyeOfTheStormSpawner in this;
			EyeOfTheStorm.init();
		}

		if ( !AddCombat )
		{
			Log("Spells: SpellsQuickslotSpawner: creating AddCombat"  );
			AddCombat = new AddCombatSpawner in this;
			AddCombat.init();
		}
		else if ( !spells_checkRes( AddCombat.resources, (string)AddCombat ) )
		{
			Log("Spells: SpellsQuickslotSpawner: " + AddCombat + " is Inconsistent" );
			delete AddCombat;
			AddCombat = new AddCombatSpawner in this;
			AddCombat.init();
		}

		if ( !AssassinSpells )
		{
			Log("Spells: SpellsQuickslotSpawner: creating AssassinSpells"  );
			AssassinSpells = new AssassinSpellsSpawner in this;
			AssassinSpells.init();
		}
		else if ( !spells_checkRes( AssassinSpells.resources, (string)AssassinSpells ) )
		{
			Log("Spells: SpellsQuickslotSpawner: " + AssassinSpells + " is Inconsistent" );
			delete AssassinSpells;
			AssassinSpells = new AssassinSpellsSpawner in this;
			AssassinSpells.init();
		}

		if ( !BloodMoonSpells )
		{
			Log("Spells: SpellsQuickslotSpawner: creating BloodMoonSpells"  );
			BloodMoonSpells = new BloodMoonSpellsSpawner in this;
			BloodMoonSpells.init();
		}
		else if ( !spells_checkRes( BloodMoonSpells.resources, (string)BloodMoonSpells ) )
		{
			Log("Spells: SpellsQuickslotSpawner: " + BloodMoonSpells + " is Inconsistent" );
			delete BloodMoonSpells;
			BloodMoonSpells = new BloodMoonSpellsSpawner in this;
			BloodMoonSpells.init();
		}

		if ( !MeteorFire )
		{
			Log("Spells: SpellsQuickslotSpawner: creating MeteorFire"  );
			MeteorFire = new MeteorFireSpawner in this;
			MeteorFire.init();
		}
		else if ( !spells_checkRes( MeteorFire.resources, (string)MeteorFire ) )
		{
			Log("Spells: SpellsQuickslotSpawner: " + MeteorFire + " is Inconsistent" );
			delete MeteorFire;
			MeteorFire = new MeteorFireSpawner in this;
			MeteorFire.init();
		}

		if ( !MeteorFrostSpells )
		{
			Log("Spells: SpellsQuickslotSpawner: creating MeteorFrostSpells"  );
			MeteorFrostSpells = new W3MeteorFrostSpellsSpawner in this;
			MeteorFrostSpells.init();
		}
		else if ( !spells_checkRes( MeteorFrostSpells.resources, (string)MeteorFrostSpells ) )
		{
			Log("Spells: SpellsQuickslotSpawner: " + MeteorFrostSpells + " is Inconsistent" );
			delete MeteorFrostSpells;
			MeteorFrostSpells = new W3MeteorFrostSpellsSpawner in this;
			MeteorFrostSpells.init();
		}

		if ( !OldGodsSpells )
		{
			Log("Spells: SpellsQuickslotSpawner: creating OldGodsSpells"  );
			OldGodsSpells = new OldGodsSpellsSpawner in this;
			OldGodsSpells.init();
		}
		else if ( !spells_checkRes( OldGodsSpells.resources, (string)OldGodsSpells ) )
		{
			Log("Spells: SpellsQuickslotSpawner: " + OldGodsSpells + " is Inconsistent" );
			delete OldGodsSpells;
			OldGodsSpells = new OldGodsSpellsSpawner in this;
			OldGodsSpells.init();
		}

		if ( !IceBlast )
		{
			Log("Spells: SpellsQuickslotSpawner: creating IceBlast" );
			IceBlast = new IceBlastSpawner in this;
			IceBlast.init();
		}
		else if ( !spells_checkRes( IceBlast.resources, (string)IceBlast ) )
		{
			Log("Spells: SpellsQuickslotSpawner: " + IceBlast + " is Inconsistent" );
			delete IceBlast;
			IceBlast = new IceBlastSpawner in this;
			IceBlast.init();
		}

		if ( !ClearHorizonSpell )
		{
			Log("Spells: SpellsQuickslotSpawner: creating ClearHorizonSpell"  );
			ClearHorizonSpell = new ClearHorizonSpellSpawner in this;
			ClearHorizonSpell.init();
		}
		else if ( !spells_checkRes( ClearHorizonSpell.resources, (string)ClearHorizonSpell ) )
		{
			Log("Spells: SpellsQuickslotSpawner: " + ClearHorizonSpell + " is Inconsistent" );
			delete ClearHorizonSpell;
			ClearHorizonSpell = new ClearHorizonSpellSpawner in this;
			ClearHorizonSpell.init();
		}

		if ( !SwordRingSpells )
		{
			Log("Spells: SpellsQuickslotSpawner: creating SwordRingSpells" );
			SwordRingSpells = new SwordRingSpellsSpawner in this;
			SwordRingSpells.init();
		}
		else if ( !spells_checkRes( SwordRingSpells.resources, (string)SwordRingSpells ) )
		{
			Log("Spells: SpellsQuickslotSpawner: " + SwordRingSpells + " is Inconsistent" );
			delete SwordRingSpells;
			SwordRingSpells = new SwordRingSpellsSpawner in this;
			SwordRingSpells.init();
		}
	
		Log("Spells: SpellsQuickslotSpawner: -------------------------------------" );
		Log("Spells: SpellsQuickslotSpawner: STRESS TEST SPAWN END" );
	}
	
}
state SpellsQuickslotSpawner_state in SpellsQuickslotSpawner
{
	var i							: int;
	var statesArray				: array<name>;

	event OnSetArray( arr : array<name> )
	{
		statesArray = arr;
		entry_func();
	}

	entry function entry_func()
	{
		processStateScatteredAssets();
	
		for( i = 0; i < statesArray.Size(); i += 1 )
		{
			Log("Spells: SpellsQuickslotSpawner, process asset state = " + statesArray[i] );
		
			processStateAssets( statesArray[i] );
		}
		
		processBuffsAssets();
	}
	
	latent function processBuffsAssets()
	{
		if ( thePlayer.HasBuff( EET_LukatielSword ) )
		{
			if ( !parent.SwordRingSpells )
			{
				Log("Spells: SpellsQuickslotSpawner: creating SwordRingSpells" + ", for Buff" );
				parent.SwordRingSpells = new SwordRingSpellsSpawner in parent;
				parent.SwordRingSpells.init();
			}
		}
		if ( thePlayer.HasBuff( EET_BlackfireShield ) )
		{
			if ( !parent.BlackFireSpells )
			{
				Log("Spells: SpellsQuickslotSpawner: creating BlackFireSpells" + ", for Buff" );
				parent.BlackFireSpells = new BlackFireSpellsSpawner in parent;
				parent.BlackFireSpells.init();
			}
		}
		if ( thePlayer.HasBuff( EET_Energyshield ) )
		{
			if ( !parent.EnergySpells )
			{
				Log("Spells: SpellsQuickslotSpawner: creating EnergySpells" + ", for Buff" );
				parent.EnergySpells = new EnergySpellsSpawner in parent;
				parent.EnergySpells.init();
			}
		}
		if ( thePlayer.HasBuff( EET_EyeOfTheStorm ) )
		{
			if ( !parent.EyeOfTheStorm )
			{
				Log("Spells: SpellsQuickslotSpawner: creating EyeOfTheStorm" + ", for Buff" );
				parent.EyeOfTheStorm = new EyeOfTheStormSpawner in parent;
				parent.EyeOfTheStorm.init();
			}
		}
		if ( thePlayer.HasBuff( EET_QuilegShield ) )
		{
			if ( !parent.QulegPyromancy )
			{
				Log("Spells: SpellsQuickslotSpawner: creating QulegPyromancy" + ", for Buff" );
				parent.QulegPyromancy = new QulegPyromancySpawner in parent;
				parent.QulegPyromancy.init();
			}
		}
		if ( thePlayer.HasBuff( EET_Wintershield ) )
		{
			if ( !parent.WinterSoulsSpells )
			{
				Log("Spells: SpellsQuickslotSpawner: creating WinterSoulsSpells" + ", for Buff" );
				parent.WinterSoulsSpells = new WinterSoulsSpellsSpawner in parent;
				parent.WinterSoulsSpells.init();
			}
		}
	}
	
	latent function processStateScatteredAssets()
	{
		Log("Spells: SpellsQuickslotSpawner, process Scattered Assets " );
	
		if ( !parent.CommonSpells )
		{
			Log("Spells: SpellsQuickslotSpawner: creating CommonSpells" );
			parent.CommonSpells = new CommonSpellsSpawner in parent;
			parent.CommonSpells.init();
		}
		else if ( !spells_checkRes( parent.CommonSpells.resources, (string)parent.CommonSpells ) )
		{
			Log("Spells: SpellsQuickslotSpawner: " + parent.CommonSpells + " is Inconsistent" );
			delete parent.CommonSpells;
			parent.CommonSpells = new CommonSpellsSpawner in parent;
			parent.CommonSpells.init();
		}
		
		if ( !parent.manAim )
		{
			Log("Spells: SpellsQuickslotSpawner: creating manAim" );
			parent.manAim = new manAimSpawner in parent;
			parent.manAim.init();
		}
		else if ( !spells_checkRes( parent.manAim.resources, (string)parent.manAim ) )
		{
			Log("Spells: SpellsQuickslotSpawner: " + parent.manAim + " is Inconsistent" );
			delete parent.manAim;
			parent.manAim = new manAimSpawner in parent;
			parent.manAim.init();
		}
		
		if ( !parent.Swordless )
		{
			Log("Spells: SpellsQuickslotSpawner: creating Swordless" );
			parent.Swordless = new SwordlessSpawner in parent;
			parent.Swordless.init();
		}
		else if ( !spells_checkRes( parent.Swordless.resources, (string)parent.Swordless ) )
		{
			Log("Spells: SpellsQuickslotSpawner: " + parent.Swordless + " is Inconsistent" );
			delete parent.Swordless;
			parent.Swordless = new SwordlessSpawner in parent;
			parent.Swordless.init();
		}
	}
	
	latent function processStateAssets( stateName : name )
	{
		var i 			: int;
	
		/*
		delete parent.FireGnosisSpells         		;
		delete parent.EnergySpells             		;
		delete parent.ScrollofBeauty           		;
		delete parent.Transference             		;
		delete parent.GreatSwampSpells           	;
		delete parent.TomeOfCarrying             	;
		delete parent.PermafrostSpells           	;
		delete parent.ForestWitchSpells          	;
		delete parent.IceEntitySpells            	;
		delete parent.RockWatcherSpells          	;
		delete parent.GraveWardenSpells          	;
		delete parent.FireEntitySpells          		;
		delete parent.BlackFireSpells           		;
		delete parent.WinterSoulsSpells         	;
		delete parent.QulegPyromancy            	 	;
		delete parent.EyeOfTheStorm             	 	;
		delete parent.AssassinSpells             	;
		delete parent.BloodMoonSpells            	;
		delete parent.MeteorFire                  	;
		delete parent.MeteorFrostSpells          	;
		delete parent.OldGodsSpells              	;
		delete parent.IceBlast                    	;
		delete parent.ClearHorizonSpell          	;
		delete parent.SwordRingSpells            	;
		delete parent.CommonSpells            		;
		*/
		
		
		
		switch( stateName )
		{
			case 'FireGnosisSpells':
				if ( !parent.FireGnosisSpells )
				{
					Log("Spells: SpellsQuickslotSpawner: creating FireGnosisSpells"  );
					parent.FireGnosisSpells = new FireGnosisSpellsSpawner in parent;
					parent.FireGnosisSpells.init();
				}
				else if ( !spells_checkRes( parent.FireGnosisSpells.resources, (string)parent.FireGnosisSpells ) )
				{
					Log("Spells: SpellsQuickslotSpawner: " + parent.FireGnosisSpells + " is Inconsistent" );
					delete parent.FireGnosisSpells;
					parent.FireGnosisSpells = new FireGnosisSpellsSpawner in parent;
					parent.FireGnosisSpells.init();
				}
				
				break;
			case 'EnergySpells':		
				if ( !parent.EnergySpells )
				{
					Log("Spells: SpellsQuickslotSpawner: creating EnergySpells"  );
					parent.EnergySpells = new EnergySpellsSpawner in parent;
					parent.EnergySpells.init();
				}
				else if ( !spells_checkRes( parent.EnergySpells.resources, (string)parent.EnergySpells ) )
				{
					Log("Spells: SpellsQuickslotSpawner: " + parent.EnergySpells + " is Inconsistent" );
					delete parent.EnergySpells;
					parent.EnergySpells = new EnergySpellsSpawner in parent;
					parent.EnergySpells.init();
				}

				break;
			case 'ScrollofBeauty':		
				if ( !parent.ScrollofBeauty )
				{
					Log("Spells: SpellsQuickslotSpawner: creating ScrollofBeauty"  );
					parent.ScrollofBeauty = new ScrollofBeautySpawner in parent;
					parent.ScrollofBeauty.init();
				}
				else if ( !spells_checkRes( parent.ScrollofBeauty.resources, (string)parent.ScrollofBeauty ) )
				{
					Log("Spells: SpellsQuickslotSpawner: " + parent.ScrollofBeauty + " is Inconsistent" );
					delete parent.ScrollofBeauty;
					parent.ScrollofBeauty = new ScrollofBeautySpawner in parent;
					parent.ScrollofBeauty.init();
				}
				
				break;
			
			case 'Transference':		
				if ( !parent.Transference )
				{
					Log("Spells: SpellsQuickslotSpawner: creating Transference" );
					parent.Transference = new TransferenceSpawner in parent;
					parent.Transference.init();
				}
				else if ( !spells_checkRes( parent.Transference.resources, (string)parent.Transference ) )
				{
					Log("Spells: SpellsQuickslotSpawner: " + parent.Transference + " is Inconsistent" );
					delete parent.Transference;
					parent.Transference = new TransferenceSpawner in parent;
					parent.Transference.init();
				}
				
				if ( !parent.AddCombat )
				{
					Log("Spells: SpellsQuickslotSpawner: creating AddCombat"  );
					parent.AddCombat = new AddCombatSpawner in parent;
					parent.AddCombat.init();
				}
				else if ( !spells_checkRes( parent.AddCombat.resources, (string)parent.AddCombat ) )
				{
					Log("Spells: SpellsQuickslotSpawner: " + parent.AddCombat + " is Inconsistent" );
					delete parent.AddCombat;
					parent.AddCombat = new AddCombatSpawner in parent;
					parent.AddCombat.init();
				}
				
				break;
			case 'GreatSwampSpells':		
				if ( !parent.GreatSwampSpells )
				{
					Log("Spells: SpellsQuickslotSpawner: creating GreatSwampSpells" );
					parent.GreatSwampSpells = new GreatSwampSpellsSpawner in parent;
					parent.GreatSwampSpells.init();
				}
				else if ( !spells_checkRes( parent.GreatSwampSpells.resources, (string)parent.GreatSwampSpells ) )
				{
					Log("Spells: SpellsQuickslotSpawner: " + parent.GreatSwampSpells + " is Inconsistent" );
					delete parent.GreatSwampSpells;
					parent.GreatSwampSpells = new GreatSwampSpellsSpawner in parent;
					parent.GreatSwampSpells.init();
				}
				
				break;
			case 'TomeOfCarrying':		
				if ( !parent.TomeOfCarrying )
				{
					Log("Spells: SpellsQuickslotSpawner: creating TomeOfCarrying"  );
					parent.TomeOfCarrying = new TomeOfCarryingSpawner in parent;
					parent.TomeOfCarrying.init();
				}
				else if ( !spells_checkRes( parent.TomeOfCarrying.resources, (string)parent.TomeOfCarrying ) )
				{
					Log("Spells: SpellsQuickslotSpawner: " + parent.TomeOfCarrying + " is Inconsistent" );
					delete parent.TomeOfCarrying;
					parent.TomeOfCarrying = new TomeOfCarryingSpawner in parent;
					parent.TomeOfCarrying.init();
				}
			
				break;
			case 'PermafrostSpells':		
				if ( !parent.PermafrostSpells )
				{
					Log("Spells: SpellsQuickslotSpawner: creating PermafrostSpells" );
					parent.PermafrostSpells = new PermafrostSpellsSpawner in parent;
					parent.PermafrostSpells.init();
				}
				else if ( !spells_checkRes( parent.PermafrostSpells.resources, (string)parent.PermafrostSpells ) )
				{
					Log("Spells: SpellsQuickslotSpawner: " + parent.PermafrostSpells + " is Inconsistent" );
					delete parent.PermafrostSpells;
					parent.PermafrostSpells = new PermafrostSpellsSpawner in parent;
					parent.PermafrostSpells.init();
				}
				
				break;
			case 'ForestWitchSpells':		
				if ( !parent.ForestWitchSpells )
				{
					Log("Spells: SpellsQuickslotSpawner: creating ForestWitchSpells" );
					parent.ForestWitchSpells = new ForestWitchSpellsSpawner in parent;
					parent.ForestWitchSpells.init();
				}
				else if ( !spells_checkRes( parent.ForestWitchSpells.resources, (string)parent.ForestWitchSpells ) )
				{
					Log("Spells: SpellsQuickslotSpawner: " + parent.ForestWitchSpells + " is Inconsistent" );
					delete parent.ForestWitchSpells;
					parent.ForestWitchSpells = new ForestWitchSpellsSpawner in parent;
					parent.ForestWitchSpells.init();
				}
				
				break;
			case 'IceEntitySpells':		
				if ( !parent.IceEntitySpells )
				{
					Log("Spells: SpellsQuickslotSpawner: creating IceEntitySpells"  );
					parent.IceEntitySpells = new IceEntitySpellsSpawner in parent;
					parent.IceEntitySpells.init();
				}
				else if ( !spells_checkRes( parent.IceEntitySpells.resources, (string)parent.IceEntitySpells ) )
				{
					Log("Spells: SpellsQuickslotSpawner: " + parent.IceEntitySpells + " is Inconsistent" );
					delete parent.IceEntitySpells;
					parent.IceEntitySpells = new IceEntitySpellsSpawner in parent;
					parent.IceEntitySpells.init();
				}
				
				break;
			case 'RockWatcherSpells':		
				if ( !parent.RockWatcherSpells )
				{
					Log("Spells: SpellsQuickslotSpawner: creating RockWatcherSpells"  );
					parent.RockWatcherSpells = new RockWatcherSpellsSpawner in parent;
					parent.RockWatcherSpells.init();
				}
				else if ( !spells_checkRes( parent.RockWatcherSpells.resources, (string)parent.RockWatcherSpells ) )
				{
					Log("Spells: SpellsQuickslotSpawner: " + parent.RockWatcherSpells + " is Inconsistent" );
					delete parent.RockWatcherSpells;
					parent.RockWatcherSpells = new RockWatcherSpellsSpawner in parent;
					parent.RockWatcherSpells.init();
				}
				
				break;
			case 'GraveWardenSpells':		
				if ( !parent.GraveWardenSpells )
				{
					Log("Spells: SpellsQuickslotSpawner: creating GraveWardenSpells"  );
					parent.GraveWardenSpells = new GraveWardenSpellsSpawner in parent;
					parent.GraveWardenSpells.init();
				}
				else if ( !spells_checkRes( parent.GraveWardenSpells.resources, (string)parent.GraveWardenSpells ) )
				{
					Log("Spells: SpellsQuickslotSpawner: " + parent.GraveWardenSpells + " is Inconsistent" );
					delete parent.GraveWardenSpells;
					parent.GraveWardenSpells = new GraveWardenSpellsSpawner in parent;
					parent.GraveWardenSpells.init();
				}
				
				break;
			case 'FireEntitySpells':		
				if ( !parent.FireEntitySpells )
				{
					Log("Spells: SpellsQuickslotSpawner: creating FireEntitySpells"  );
					parent.FireEntitySpells = new FireEntitySpellsSpawner in parent;
					parent.FireEntitySpells.init();
				}
				else if ( !spells_checkRes( parent.FireEntitySpells.resources, (string)parent.FireEntitySpells ) )
				{
					Log("Spells: SpellsQuickslotSpawner: " + parent.FireEntitySpells + " is Inconsistent" );
					delete parent.FireEntitySpells;
					parent.FireEntitySpells = new FireEntitySpellsSpawner in parent;
					parent.FireEntitySpells.init();
				}
				
				break;
			case 'BlackFireSpells':		
				if ( !parent.BlackFireSpells )
				{
					Log("Spells: SpellsQuickslotSpawner: creating BlackFireSpells" );
					parent.BlackFireSpells = new BlackFireSpellsSpawner in parent;
					parent.BlackFireSpells.init();
				}
				else if ( !spells_checkRes( parent.BlackFireSpells.resources, (string)parent.BlackFireSpells ) )
				{
					Log("Spells: SpellsQuickslotSpawner: " + parent.BlackFireSpells + " is Inconsistent" );
					delete parent.BlackFireSpells;
					parent.BlackFireSpells = new BlackFireSpellsSpawner in parent;
					parent.BlackFireSpells.init();
				}
				
				break;
			
			// TROPHY
			case 'WinterSoulsSpells':		
				if ( !parent.WinterSoulsSpells )
				{
					Log("Spells: SpellsQuickslotSpawner: creating WinterSoulsSpells"  );
					parent.WinterSoulsSpells = new WinterSoulsSpellsSpawner in parent;
					parent.WinterSoulsSpells.init();
				}
				else if ( !spells_checkRes( parent.WinterSoulsSpells.resources, (string)parent.WinterSoulsSpells ) )
				{
					Log("Spells: SpellsQuickslotSpawner: " + parent.WinterSoulsSpells + " is Inconsistent" );
					delete parent.WinterSoulsSpells;
					parent.WinterSoulsSpells = new WinterSoulsSpellsSpawner in parent;
					parent.WinterSoulsSpells.init();
				}
				
				break;
			case 'QulegPyromancy':		
				if ( !parent.QulegPyromancy )
				{
					Log("Spells: SpellsQuickslotSpawner: creating QulegPyromancy"  );
					parent.QulegPyromancy = new QulegPyromancySpawner in parent;
					parent.QulegPyromancy.init();
				}
				else if ( !spells_checkRes( parent.QulegPyromancy.resources, (string)parent.QulegPyromancy ) )
				{
					Log("Spells: SpellsQuickslotSpawner: " + parent.QulegPyromancy + " is Inconsistent" );
					delete parent.QulegPyromancy;
					parent.QulegPyromancy = new QulegPyromancySpawner in parent;
					parent.QulegPyromancy.init();
				}
				
				break;
			case 'EyeOfTheStorm':		
				if ( !parent.EyeOfTheStorm )
				{
					Log("Spells: SpellsQuickslotSpawner: creating EyeOfTheStorm"  );
					parent.EyeOfTheStorm = new EyeOfTheStormSpawner in parent;
					parent.EyeOfTheStorm.init();
				}
				else if ( !spells_checkRes( parent.EyeOfTheStorm.resources, (string)parent.EyeOfTheStorm ) )
				{
					Log("Spells: SpellsQuickslotSpawner: " + parent.EyeOfTheStorm + " is Inconsistent" );
					delete parent.EyeOfTheStorm;
					parent.EyeOfTheStorm = new EyeOfTheStormSpawner in parent;
					parent.EyeOfTheStorm.init();
				}
				
				if ( !parent.AddCombat )
				{
					Log("Spells: SpellsQuickslotSpawner: creating AddCombat"  );
					parent.AddCombat = new AddCombatSpawner in parent;
					parent.AddCombat.init();
				}
				else if ( !spells_checkRes( parent.AddCombat.resources, (string)parent.AddCombat ) )
				{
					Log("Spells: SpellsQuickslotSpawner: " + parent.AddCombat + " is Inconsistent" );
					delete parent.AddCombat;
					parent.AddCombat = new AddCombatSpawner in parent;
					parent.AddCombat.init();
				}
				
				break;
			case 'AssassinSpells':		
				if ( !parent.AssassinSpells )
				{
					Log("Spells: SpellsQuickslotSpawner: creating AssassinSpells"  );
					parent.AssassinSpells = new AssassinSpellsSpawner in parent;
					parent.AssassinSpells.init();
				}
				else if ( !spells_checkRes( parent.AssassinSpells.resources, (string)parent.AssassinSpells ) )
				{
					Log("Spells: SpellsQuickslotSpawner: " + parent.AssassinSpells + " is Inconsistent" );
					delete parent.AssassinSpells;
					parent.AssassinSpells = new AssassinSpellsSpawner in parent;
					parent.AssassinSpells.init();
				}
				
				break;
			case 'BloodMoonSpells':		
				if ( !parent.BloodMoonSpells )
				{
					Log("Spells: SpellsQuickslotSpawner: creating BloodMoonSpells"  );
					parent.BloodMoonSpells = new BloodMoonSpellsSpawner in parent;
					parent.BloodMoonSpells.init();
				}
				else if ( !spells_checkRes( parent.BloodMoonSpells.resources, (string)parent.BloodMoonSpells ) )
				{
					Log("Spells: SpellsQuickslotSpawner: " + parent.BloodMoonSpells + " is Inconsistent" );
					delete parent.BloodMoonSpells;
					parent.BloodMoonSpells = new BloodMoonSpellsSpawner in parent;
					parent.BloodMoonSpells.init();
				}
				
				break;
			case 'MeteorFire':		
				if ( !parent.MeteorFire )
				{
					Log("Spells: SpellsQuickslotSpawner: creating MeteorFire"  );
					parent.MeteorFire = new MeteorFireSpawner in parent;
					parent.MeteorFire.init();
				}
				else if ( !spells_checkRes( parent.MeteorFire.resources, (string)parent.MeteorFire ) )
				{
					Log("Spells: SpellsQuickslotSpawner: " + parent.MeteorFire + " is Inconsistent" );
					delete parent.MeteorFire;
					parent.MeteorFire = new MeteorFireSpawner in parent;
					parent.MeteorFire.init();
				}
				
				break;
			case 'W3MeteorFrostSpells':		
				if ( !parent.MeteorFrostSpells )
				{
					Log("Spells: SpellsQuickslotSpawner: creating MeteorFrostSpells"  );
					parent.MeteorFrostSpells = new W3MeteorFrostSpellsSpawner in parent;
					parent.MeteorFrostSpells.init();
				}
				else if ( !spells_checkRes( parent.MeteorFrostSpells.resources, (string)parent.MeteorFrostSpells ) )
				{
					Log("Spells: SpellsQuickslotSpawner: " + parent.MeteorFrostSpells + " is Inconsistent" );
					delete parent.MeteorFrostSpells;
					parent.MeteorFrostSpells = new W3MeteorFrostSpellsSpawner in parent;
					parent.MeteorFrostSpells.init();
				}
				
				break;
			case 'OldGodsSpells':		
				if ( !parent.OldGodsSpells )
				{
					Log("Spells: SpellsQuickslotSpawner: creating OldGodsSpells"  );
					parent.OldGodsSpells = new OldGodsSpellsSpawner in parent;
					parent.OldGodsSpells.init();
				}
				else if ( !spells_checkRes( parent.OldGodsSpells.resources, (string)parent.OldGodsSpells ) )
				{
					Log("Spells: SpellsQuickslotSpawner: " + parent.OldGodsSpells + " is Inconsistent" );
					delete parent.OldGodsSpells;
					parent.OldGodsSpells = new OldGodsSpellsSpawner in parent;
					parent.OldGodsSpells.init();
				}
				
				break;
			case 'IceBlast':		
				if ( !parent.IceBlast )
				{
					Log("Spells: SpellsQuickslotSpawner: creating IceBlast" );
					parent.IceBlast = new IceBlastSpawner in parent;
					parent.IceBlast.init();
				}
				else if ( !spells_checkRes( parent.IceBlast.resources, (string)parent.IceBlast ) )
				{
					Log("Spells: SpellsQuickslotSpawner: " + parent.IceBlast + " is Inconsistent" );
					delete parent.IceBlast;
					parent.IceBlast = new IceBlastSpawner in parent;
					parent.IceBlast.init();
				}
				
				break;
			case 'ClearHorizonSpell':		
				if ( !parent.ClearHorizonSpell )
				{
					Log("Spells: SpellsQuickslotSpawner: creating ClearHorizonSpell"  );
					parent.ClearHorizonSpell = new ClearHorizonSpellSpawner in parent;
					parent.ClearHorizonSpell.init();
				}
				else if ( !spells_checkRes( parent.ClearHorizonSpell.resources, (string)parent.ClearHorizonSpell ) )
				{
					Log("Spells: SpellsQuickslotSpawner: " + parent.ClearHorizonSpell + " is Inconsistent" );
					delete parent.ClearHorizonSpell;
					parent.ClearHorizonSpell = new ClearHorizonSpellSpawner in parent;
					parent.ClearHorizonSpell.init();
				}
				
				break;
			case 'SwordRingSpells':		
				if ( !parent.SwordRingSpells )
				{
					Log("Spells: SpellsQuickslotSpawner: creating SwordRingSpells" );
					parent.SwordRingSpells = new SwordRingSpellsSpawner in parent;
					parent.SwordRingSpells.init();
				}
				else if ( !spells_checkRes( parent.SwordRingSpells.resources, (string)parent.SwordRingSpells ) )
				{
					Log("Spells: SpellsQuickslotSpawner: " + parent.SwordRingSpells + " is Inconsistent" );
					delete parent.SwordRingSpells;
					parent.SwordRingSpells = new SwordRingSpellsSpawner in parent;
					parent.SwordRingSpells.init();
				}
				
				break;
			default : 
				break;
		}
	}
	
	
	
	
	event OnEnterState( prevStateName : name )
	{
		theGame.GetEntitiesByTag('SpellsQuickslotSpawner', parent.ents );
		Log("Spells: SpellsQuickslotSpawner quantity = " + parent.ents.Size() );
	}
	

}
