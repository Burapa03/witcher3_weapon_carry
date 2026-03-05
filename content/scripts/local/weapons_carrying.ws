
/*
[Exploration]
IK_0=(Action=ToggleRoachWeapCarry)

[Horse]
IK_0=(Action=ToggleRoachWeapCarry)



exec function anima( optional i : int )
{
	var names 						: array< name >;
	var animsett					: SAnimatedComponentSlotAnimationSettings;
	
	
	names.Clear();
	names.PushBack('man_npc_sword_1hand_draw_right');
	names.PushBack('man_npc_sword_1hand_draw_right_axe');
	names.PushBack('man_npc_sword_1hand_holster_right');
	names.PushBack('man_npc_sword_1hand_holster_right_axe');
	names.PushBack('man_npc_sword_2hand_draw');
	names.PushBack('man_npc_sword_2hand_draw_far');
	names.PushBack('man_npc_sword_2hand_holster');
	names.PushBack('man_npc_sword_2hand_holster_far');
	names.PushBack('man_npc_longsword_draw_to_idle_lp');
	names.PushBack('man_npc_longsword_draw_to_idle_rp');
	names.PushBack('man_npc_longsword_idle_to_holster_lp');
	names.PushBack('man_npc_longsword_idle_to_holster_rp');
	names.PushBack('man_npc_2hhammer_draw_to_idle_lp');
	names.PushBack('man_npc_2hhammer_draw_to_idle_rp_axe');
	names.PushBack('man_npc_2hhammer_draw_to_idle_rp_halberd');
	names.PushBack('man_npc_2hhammer_idle_to_holster_lp_axe');
	names.PushBack('man_npc_2hhammer_idle_to_holster_lp_halberd');
	names.PushBack('man_npc_2hhammer_idle_to_holster_rp');
	names.PushBack('man_npc_2hdruid_castspell_dwn');
	names.PushBack('man_npc_2hdruid_castspell_fwd');
	names.PushBack('man_npc_2hdruid_summon_staff');
	names.PushBack('man_npc_2hdruid_unsummon_staff');
	names.PushBack('magicBuffsword');
	


	theGame.GetGuiManager().ShowNotification( names.Size() );
	
		animsett.blendIn = 0.5f;
		animsett.blendOut = 0.5f;
		
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( names[i], 'PLAYER_SLOT', animsett );
		theGame.GetGuiManager().ShowNotification( names[i] );
}

exec function check( n : name )
{
	theGame.witcherLog.AddMessage( "playerStopAction  " + thePlayer.GetBehaviorVariable( 'playerStopAction') );
	theGame.witcherLog.AddMessage( "playerExplorationAction  " + (int)thePlayer.GetBehaviorVariable( 'playerExplorationAction') );
	theGame.witcherLog.AddMessage( "inJumpState  " + thePlayer.GetBehaviorVariable( 'inJumpState') );
	
}

exec function anim( n : name )
{
	var names 						: array< name >;
	var animsett					: SAnimatedComponentSlotAnimationSettings;


	
		animsett.blendIn = 0.5f;
		animsett.blendOut = 0.5f;
		
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( n, 'PLAYER_SLOT', animsett );
		theGame.GetGuiManager().ShowNotification( n );
}


exec function actlocks()
{
	var locks 	: array<SInputActionLock>;
	var i 		: int;
	
		locks.Clear();
		locks = thePlayer.GetActionLocks(EIAB_RadialMenu);
	
		for(i=0; i<locks.Size(); i+=1)
		{
			theGame.witcherLog.AddMessage( locks[i].sourceName );
		}
		
		theGame.witcherLog.AddMessage( thePlayer.GetBIsInputAllowed() );
		thePlayer.OnCombatActionEndComplete();
}


exec function comptest()
{
	var scabbardsComp : CComponent;
	
	scabbardsComp = (CComponent)( thePlayer.GetComponent( "scabbards_skeleton" ) );
	theGame.witcherLog.AddMessage( (string)scabbardsComp );
	theGame.witcherLog.AddMessage( (string)scabbardsComp.GetEntity() );
	
}

exec function horsecheck()
{
	var Configsw 																: CInGameConfigWrapper;

	Configsw = theGame.GetInGameConfigWrapper();

	if ( !Configsw.GetVarValue('weapons_carrying_swords_main', 'carrying_steel_roach') )
	{
		Configsw.SetVarValue( 'weapons_carrying_swords_main', 'carrying_steel_roach', "true" );
		Configsw.SetVarValue( 'weapons_carrying_swords_main', 'carrying_enable_changes_swords', "true" );
		theGame.GetGuiManager().ShowNotification( "horse check" );
	}
	else
	{
		Configsw.SetVarValue( 'weapons_carrying_swords_main', 'carrying_steel_roach', "false" );
		Configsw.SetVarValue( 'weapons_carrying_swords_main', 'carrying_enable_changes_swords', "true" );
	}
}



exec function getscabcomp()
{
	theGame.GetGuiManager().ShowNotification( GetInvisibleEnt().scabsteelcomp );
}

exec function getxbow()
{
	theGame.GetGuiManager().ShowNotification( theGame.GetEntityByTag( 'xbow_on_roach_invmod' ) );
}
exec function getsteel()
{
	theGame.GetGuiManager().ShowNotification( theGame.GetEntityByTag( 'steel_sword_on_roach_invmod' ) );
}

exec function getswords()
{
	var dummies											: array<CEntity>;
	
	theGame.GetEntitiesByTag('steel_sword_on_roach_invmod',dummies);

	theGame.GetGuiManager().ShowNotification( dummies.Size() );
}
exec function getscabs()
{
	var dummies											: array<CEntity>;
	
	theGame.GetEntitiesByTag('steel_scab_on_roach_invmod',dummies);

	theGame.GetGuiManager().ShowNotification( dummies.Size() );
}

exec function getscab0()
{
	theGame.GetGuiManager().ShowNotification( theGame.GetEntityByTag( 'steel_scab_on_roach_invmod' ) );
}
exec function getscab1()
{
	theGame.GetGuiManager().ShowNotification( theGame.GetEntityByTag( 'silver_scab_on_roach_invmod' ) );
}
*/


function GetInvisibleEnt() : W3InvisibleWeapons
{
	var ent 			 : W3InvisibleWeapons;
	
	ent = (W3InvisibleWeapons)theGame.GetEntityByTag( 'invisibleweaponschecker' );
	return ent;
}

exec function ghost_of_the_sun()
{
	if( !thePlayer.inv.HasItem('ghost_of_the_sun') )
		thePlayer.inv.AddAnItem('ghost_of_the_sun', 1);
}

class W3InvisibleWeapons extends CEntity
{
	var Configsw 																: CInGameConfigWrapper;
	var steelid,silverid, xid, bid 												: SItemUniqueId;
	var xbow, swordsteel, swordsilver, effect 									: CEntity;
	var scabbards,swords 														: array<SItemUniqueId>; 
	var sw 																		: int; 
	var n, lenght 																: Float; 
	var weaponSlotMatrix 														: Matrix;
	var weaponTipPosition 														: Vector;
	var Without_Animation, Visual_Effect, Optional_Animation,Left_Hand_Effect 	: Bool;
	var steelcomp, silvercomp, scabsilvercomp, scabsteelcomp					: CDrawableComponent;
	var weaponType 																: EPlayerWeapon;
	var swordst,swordsi 														: CWitcherSword; 
	var steelscabcopy, silverscabcopy, steelcopy, silvercopy, xbowcopy			: CEntity;
	var meshComponent 															: CMeshComponent;
	
	var xbow_hidden, force_hide_xbow, unequipping_xbow							: bool;
	var xbow_dummy, steel_dummy, silver_dummy, steelcopycopy, silvercopycopy	: CEntity;
	var xbowcopycomp, steelcopycomp, steelscabcopycomp, silvercopycomp			: CMeshComponent;
	var holds_steel, holds_xbow, can_hide_xbow, on_horse, pea_action	        : bool;
	var draws_xbow, holsters_xbow, holds_silver, should_reset_sett 				: bool;
	var steel_scale_set, silver_scale_set, cant_hide_steel, cant_hide_silver	: bool;
	var animsett					: SAnimatedComponentSlotAnimationSettings;
	var checkCutsceneAndSword	: bool; default checkCutsceneAndSword = false;

	event OnSpawned( spawnData : SEntitySpawnData )
	{
		WeaponsCarrying_LogStuff("W3InvisibleWeapons spawned");
	
		CreateAttachment( thePlayer );
		AddTimer('invisible_weapons', 0.01, true);
		
		//AddTimer('invisible_weapons2', 0.01, true);
		
		Configsw = theGame.GetInGameConfigWrapper();

		animsett.blendIn = 0.5f;
		animsett.blendOut = 0.5f;
		
		theInput.RegisterListener( this, 'OnToggleRoachWeapCarry', 				'ToggleRoachWeapCarry' );
	}

	event OnToggleRoachWeapCarry( action : SInputAction )
	{
		if ( IsPressed(action) )
		{
			if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'carrying_steel_body') )
			{
				if ( !Configsw.GetVarValue('weapons_carrying_swords_main', 'carrying_steel_roach') )
				{
					Configsw.SetVarValue( 'weapons_carrying_swords_main', 'carrying_steel_roach', "true" );
				}
				else
				{
					Configsw.SetVarValue( 'weapons_carrying_swords_main', 'carrying_steel_roach', "false" );
				}
			}
			if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'carrying_silver_body') )
			{
				if ( !Configsw.GetVarValue('weapons_carrying_swords_main', 'carrying_silver_roach') )
				{
					Configsw.SetVarValue( 'weapons_carrying_swords_main', 'carrying_silver_roach', "true" );
				}
				else
				{
					Configsw.SetVarValue( 'weapons_carrying_swords_main', 'carrying_silver_roach', "false" );
				}
			}
			
			if ( Configsw.GetVarValue('weapons_carrying_xbow_main', 'xbow_on_hip') )
			{
				if ( !Configsw.GetVarValue('weapons_carrying_xbow_main', 'xbow_on_roach') )
				{
					Configsw.SetVarValue( 'weapons_carrying_xbow_main', 'xbow_on_roach', "true" );
				}
				else
				{
					Configsw.SetVarValue( 'weapons_carrying_xbow_main', 'xbow_on_roach', "false" );
				}
			}
			
			Configsw.SetVarValue( 'weapons_carrying_swords_main', 'carrying_enable_changes_swords', "true" );
			Configsw.SetVarValue( 'weapons_carrying_xbow_main', 'carrying_enable_changes_xbow', "true" );
		}
	}

	timer function CheckCutsceneAndSwordStartTimer( deltaTime : float , id : int)
	{
		AddTimer('CheckCutsceneAndSwordTimer', 0.5, true);
	}
	timer function CheckCutsceneAndSwordTimer( deltaTime : float , id : int)
	{
		var item : SItemUniqueId;

		if( !( thePlayer.IsWeaponHeld( 'steelsword' ) || thePlayer.IsWeaponHeld( 'silversword' ) || thePlayer.IsEffectActive('invisible' ) ) && GetWitcherPlayer().GetItemEquippedOnSlot(EES_SteelSword, item) && GetWitcherPlayer().GetItemEquippedOnSlot(EES_SilverSword, item) ) checkCutsceneAndSword = true;
		else checkCutsceneAndSword = false;
	}

	function SetCutsceneEnd()
	{
		checkCutsceneAndSword = false;
	}

	function CheckCutsceneAndSwordTrig() : bool
	{
		return checkCutsceneAndSword;
	}

	timer function set_steelcomp_visible( deltaTime : float , id : int)
	{	
		steelcomp.SetVisible(true); 
	}
	timer function set_steelcomp_invisible( deltaTime : float , id : int)
	{	
		steelcomp.SetVisible(false); 
	}
	
	function set_cant_hide_steel( value : bool )
	{
		cant_hide_steel = value;
	}
	function set_cant_hide_silver( value : bool )
	{
		cant_hide_silver = value;
	}
	
	
	timer function unblock_sword_actions( deltaTime : float , id : int)
	{	
		thePlayer.UnblockAction( EIAB_LightAttacks, 'invisible_weapons' );
		thePlayer.UnblockAction( EIAB_HeavyAttacks, 'invisible_weapons' );
	}
	
	timer function check_player_actions_invisibility( deltaTime : float , optional id : int)
	{	
		if ( thePlayer.GetPlayerAction() != PEA_None || thePlayer.GetBehaviorVariable( 'inJumpState') != 0 )
		{
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', animsett );
		}
	}
	timer function check_player_actions_invisibility_del( deltaTime : float , optional id : int)
	{	
		RemoveTimer('check_player_actions_invisibility');
	}
	
	timer function teleport_xbowcopy( deltaTime : float , id : int)
	{	
		var pos : Vector;
		
		pos = thePlayer.GetWorldPosition();
		pos.Z -= 1;
		
		
		xbowcopy.BreakAttachment();
		xbowcopy.Teleport( pos );
		/*
		if ( xbowcopycomp.IsVisible() )
		{
			xbowcopycomp.SetVisible(false);
		}
		*/
	}
	
	timer function draw_xbow( deltaTime : float , id : int)
	{	
		xbow.SetHideInGame(false);
		if ( xbow_hidden )
		{
			xbow_hidden = false;
		}
		
		
		if ( can_hide_xbow )
		{
			can_hide_xbow = false;
		}
		
		if ( Configsw.GetVarValue('weapons_carrying_xbow_main', 'xbow_on_hip') )
		{
			xbowcopy.BreakAttachment();
			xbowcopy.CreateAttachment( thePlayer, 'l_weapon' );
			AddTimer('teleport_xbowcopy', 0.5 );
		}
		else
		{
			if ( xbowcopycomp.IsVisible() )
			{
				xbowcopycomp.SetVisible(false);
			}
		}
		
	}
	
	timer function holster_xbow( deltaTime : float , id : int)
	{
		if ( !can_hide_xbow )
		{
			can_hide_xbow = true;
			if ( Configsw.GetVarValue('weapons_carrying_xbow_main', 'xbow_on_hip') )
			{
				Configsw.SetVarValue( 'weapons_carrying_xbow_main', 'carrying_enable_changes_xbow', "true" );
			}
		}
	}
	
	function actual_hiding_xbow()
	{
		xbow.SetHideInGame(false);
		xbow.SetHideInGame(true);
		
		if ( !xbow_hidden )
		{
			xbow_hidden = true;
		}
		
		if ( !xbowcopycomp.IsVisible() && !theGame.GetEntityByTag( 'xbow_on_roach_boatmod' ) && !theGame.GetEntityByTag( 'xbow_campfire' ) )
		{
			xbowcopycomp.SetVisible(true);
		}
	}
	
	// <--SwordsOnHipWhenCloaked
	function is_wearing_cloak() : bool
	{
		var equipped_items : array<SItemUniqueId>;
		var found_cloak : bool;
		var i : int;

		found_cloak = false;
		
		equipped_items = GetWitcherPlayer().GetEquippedItems();

		for ( i = 0; i < equipped_items.Size() ; i += 1 )
		{
			if (item_cloak_check(equipped_items[i]))
			{
				found_cloak = true;
				break;
			}
		}

		return found_cloak;
	}	

	function item_cloak_check( item:SItemUniqueId ) : bool
	{
		var item_name : CName;
		var item_name_string : string;
		var has_ahw_tag, is_cloak, is_cape, passed_check : bool;
		
		passed_check = false;

		item_name = thePlayer.inv.GetItemName( item );

		item_name_string = NameToString( item_name );
		
		has_ahw_tag = thePlayer.inv.ItemHasTag( item, 'AHW' );
		is_cloak = StrContains( item_name_string, "Cloak" );
		is_cape = StrContains( item_name_string, "Cape" );

		if( has_ahw_tag || is_cloak || is_cape || item_name == 'Traveler Kontusz' || item_name == 'NGP Traveler Kontusz' )
		{
			passed_check = true;
		}

		return passed_check;
	}

	function swap_for_vanilla_weapons()
	{
		if ( silvercomp && !silvercomp.IsVisible() )
		{
			silvercomp.SetScale( Vector ( 1, 1, 1 ) );
			silvercomp.SetVisible(true);
		}
		if ( steelcomp && !steelcomp.IsVisible() )
		{
			steelcomp.SetScale( Vector ( 1, 1, 1 ) );
			steelcomp.SetVisible(true);	
		}
		if ( scabsilvercomp && !scabsilvercomp.IsVisible() )
		{
			scabsilvercomp.SetScale( Vector ( 1, 1, 1 ) );
			scabsilvercomp.SetVisible(true);
		}
		if ( scabsteelcomp && !scabsteelcomp.IsVisible() )
		{
			scabsteelcomp.SetScale( Vector ( 1, 1, 1 ) );
			scabsteelcomp.SetVisible(true);	
		}
		if ( xbow && xbow_hidden)
		{
			xbow.SetHideInGame(false);
			xbow_hidden = false;
		}

		silverscabcopy.Destroy();
		steelscabcopy.Destroy();
		steelcopy.Destroy();
		silvercopy.Destroy();
		xbowcopy.Destroy();
	}
	// SwordsOnHipWhenCloaked-->
	
	timer function invisible_weapons( deltaTime : float , id : int)
	{	
		//if( !thePlayer.GetInventory().HasItem( 'ghost_of_the_sun' ) ) {	return; }

		if ( thePlayer.IsEffectActive('invisible' ) )
		{
			silverscabcopy.Destroy();
			steelscabcopy.Destroy();
			steelcopy.Destroy();
			silvercopy.Destroy();
			xbowcopy.Destroy();
			return;
		}

		// <--SwordsOnHipWhenCloaked
		if ( !is_wearing_cloak() )
		{
			swap_for_vanilla_weapons();
			
			theGame.GetInGameConfigWrapper().SetVarValue('weapons_carrying', 'disable_weapcarry_mod', 'true');
		}
		else
		{
			theGame.GetInGameConfigWrapper().SetVarValue('weapons_carrying', 'disable_weapcarry_mod', 'false');
		}
		// SwordsOnHipWhenCloaked-->

		if( !wcarrymod() ) {	return; }
	
		//if ( FactsQuerySum("geralt_meditates")>0 ) {	return; }
		/*
		if ( thePlayer.GetPlayerAction() != PEA_None )
		{
			if ( FactsQuerySum("holsters_been_called") >0 )
			{
				thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', animsett );
			}
		}
		*/
		
		if ( should_reset_sett )
		{
			should_reset_sett = false;
			reset_steel_changes();
			reset_silver_changes();
		}
	
		if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'carrying_hide_steel') )
		{
			if ( steel_scale_set )
			{
				if ( !steelcomp.IsVisible() )
				{
					//steelcomp.SetVisible(true); 
				}
			}
			else
			{
				if ( steelcomp.IsVisible() )
				{
					steelcomp.SetVisible(false); 
				}
			}
		}
		if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'carrying_hide_silver') )
		{
			if ( silver_scale_set )
			{
				if ( !silvercomp.IsVisible() )
				{
					//steelcomp.SetVisible(true); 
				}
			}
			else
			{
				if ( silvercomp.IsVisible() )
				{
					silvercomp.SetVisible(false); 
				}
			}
		}
	
	
	
		Check_Xbow_Carrrying();
		
		Check_Steel_Carrrying();
		
		Check_Silver_Carrrying();
	
	
		if ( thePlayer.IsUsingHorse() )
		{
			if ( !on_horse )
			{
				if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'auto_roach_equip') )
				{
					if ( !Configsw.GetVarValue('weapons_carrying_swords_main', 'carrying_steel_roach') && Configsw.GetVarValue('weapons_carrying_swords_main', 'carrying_hide_steel') )
					{
						Configsw.SetVarValue( 'weapons_carrying_swords_main', 'carrying_steel_roach', "true" );
						FactsAdd("should_unequip_roach_steel");
					}
					if ( !Configsw.GetVarValue('weapons_carrying_swords_main', 'carrying_silver_roach') && Configsw.GetVarValue('weapons_carrying_swords_main', 'carrying_hide_silver') )
					{
						Configsw.SetVarValue( 'weapons_carrying_swords_main', 'carrying_silver_roach', "true" );
						FactsAdd("should_unequip_roach_silver");
					}
					Configsw.SetVarValue( 'weapons_carrying_swords_main', 'carrying_enable_changes_swords', "true" );
				}
				if ( Configsw.GetVarValue('weapons_carrying_xbow_main', 'auto_roach_equip_xbow') && Configsw.GetVarValue('weapons_carrying_xbow_main', 'hide_xbow') )
				{
					if ( !Configsw.GetVarValue('weapons_carrying_xbow_main', 'xbow_on_roach') )
					{
						Configsw.SetVarValue( 'weapons_carrying_xbow_main', 'xbow_on_roach', "true" );
						FactsAdd("should_unequip_roach_xbow");
					}
					Configsw.SetVarValue( 'weapons_carrying_xbow_main', 'carrying_enable_changes_xbow', "true" );
				}
				on_horse = true;
			}
		}
		else
		{
			if ( on_horse )
			{
				if ( FactsQuerySum("should_unequip_roach_steel") >0 )
				{
					Configsw.SetVarValue( 'weapons_carrying_swords_main', 'carrying_steel_roach', "false" );
					FactsRemove("should_unequip_roach_steel");
				}
				if ( FactsQuerySum("should_unequip_roach_silver") >0 )
				{
					Configsw.SetVarValue( 'weapons_carrying_swords_main', 'carrying_silver_roach', "false" );
					FactsRemove("should_unequip_roach_silver");
				}
				Configsw.SetVarValue( 'weapons_carrying_swords_main', 'carrying_enable_changes_swords', "true" );
				
				if ( FactsQuerySum("should_unequip_roach_xbow") >0 )
				{
					Configsw.SetVarValue( 'weapons_carrying_xbow_main', 'xbow_on_roach', "false" );
					FactsRemove("should_unequip_roach_xbow");
					Configsw.SetVarValue( 'weapons_carrying_xbow_main', 'carrying_enable_changes_xbow', "true" );
				}
				
				on_horse = false;
			}
		}

		if ( !Configsw.GetVarValue('weapons_carrying_swords_main', 'auto_roach_equip') )
		{
			if ( FactsQuerySum("should_unequip_roach_steel") >0 || FactsQuerySum("should_unequip_roach_silver") >0 )
			{
				if ( FactsQuerySum("should_unequip_roach_steel") >0 )
				{
					Configsw.SetVarValue( 'weapons_carrying_swords_main', 'carrying_steel_roach', "false" );
					FactsRemove("should_unequip_roach_steel");
				}
				if ( FactsQuerySum("should_unequip_roach_silver") >0 )
				{
					Configsw.SetVarValue( 'weapons_carrying_swords_main', 'carrying_silver_roach', "false" );
					FactsRemove("should_unequip_roach_silver");
				}
				Configsw.SetVarValue( 'weapons_carrying_swords_main', 'carrying_enable_changes_swords', "true" );
			}
		}
		if ( !Configsw.GetVarValue('weapons_carrying_xbow_main', 'auto_roach_equip_xbow') )
		{
			if ( FactsQuerySum("should_unequip_roach_xbow") >0 )
			{
				Configsw.SetVarValue( 'weapons_carrying_xbow_main', 'xbow_on_roach', "false" );
				FactsRemove("should_unequip_roach_xbow");
				Configsw.SetVarValue( 'weapons_carrying_xbow_main', 'carrying_enable_changes_xbow', "true" );
			}
		}
	
	
		//////    xbow 
		if ( Configsw.GetVarValue('weapons_carrying_xbow_main', 'hide_xbow') )
		{	
		
			if ( !thePlayer.GetInventory().IsItemHeld(xid) )
			{
				if ( draws_xbow )
				{
					draws_xbow = false;
				}
				if ( holsters_xbow )
				{
					holsters_xbow = false;
				}
				if ( !can_hide_xbow )
				{
					can_hide_xbow = true;
				}
				
				if ( xbowcopy && !xbowcopy.HasAttachment() )
				{
					Configsw.SetVarValue( 'weapons_carrying_xbow_main', 'carrying_enable_changes_xbow', "true" );
					//theGame.witcherLog.AddMessage("XBOW HAS NO ATTACHMENT");
				}
			}
			else
			if ( thePlayer.rangedWeapon.GetCurrentStateName() == 'State_WeaponDraw' )
			{
				if ( !draws_xbow )
				{
					draws_xbow = true;
					//AddTimer('draw_xbow', StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'weapons_carrying_xbow_main', 'debug_show_xbow' ) ) );
					AddTimer('draw_xbow', 0.2 );
					effect_xbow_draw_carrying();
					//theGame.witcherLog.AddMessage("DRAWS XBOW");
				}
			}
			else
			if ( thePlayer.rangedWeapon.GetCurrentStateName() == 'State_WeaponHolster' )
			{
				if ( !holsters_xbow )
				{
					holsters_xbow = true;
					//AddTimer('holster_xbow', StringToFloat( theGame.GetInGameConfigWrapper().GetVarValue( 'weapons_carrying_xbow_main', 'debug_xbow_hide' ) ) );
					AddTimer('holster_xbow', 0.15 );
					effect_xbow_draw_carrying( true );
					//theGame.witcherLog.AddMessage("HOLSTERS XBOW");
				}
			}
			else
			{
				if ( draws_xbow )
				{
					draws_xbow = false;
				}
				if ( holsters_xbow )
				{
					holsters_xbow = false;
				}
				if ( can_hide_xbow )
				{
					can_hide_xbow = false;
				}
			}
			
			if ( can_hide_xbow )
			{
				actual_hiding_xbow();
			}
		}
		else
		{
			if ( xbow_hidden )
			{
				xbow.SetHideInGame(false);
				xbow_hidden = false;
				//theGame.witcherLog.AddMessage("xbow is not hidden");
			}
			if ( can_hide_xbow )
			{
				can_hide_xbow = false;
			}
			if ( unequipping_xbow )
			{
				unequipping_xbow = false;
			}
		}
		
		
		if ( 	Configsw.GetVarValue('weapons_carrying_xbow', 		'carrying_enable_changes_xbow') 
			||  Configsw.GetVarValue('weapons_carrying_xbow_main', 	'carrying_enable_changes_xbow') 
			|| 	Configsw.GetVarValue('weapons_carrying_xbow_hip', 	'carrying_enable_changes_xbow')  )
		{
			if ( xbowcopy )
			{
				if ( Configsw.GetVarValue('weapons_carrying_xbow_main', 'xbow_on_roach') )
				{
					placeweapons_carrying_xbow_roach();
					//theGame.witcherLog.AddMessage(" PLACING XBOW ROACH");
				}
				else if ( Configsw.GetVarValue('weapons_carrying_xbow_main', 'xbow_on_hip') )
				{
					//theGame.witcherLog.AddMessage(" PLACING XBOW HIP");
					placeweapons_carrying_xbow_hip();
				}
				else
				{
					reset_xbow_changes();
				}
			}
			else
			{
				reset_xbow_changes();
			}
		}
		
		
		
		// STEEL SWORD
		if ( 	 Configsw.GetVarValue('weapons_carrying_sword_steel', 		'carrying_enable_changes') 
			  || Configsw.GetVarValue('weapons_carrying_sword_steel_body', 	'carrying_enable_changes') 
			  || Configsw.GetVarValue('weapons_carrying_swords_main', 		'carrying_enable_changes_swords') 
			  || Configsw.GetVarValue('weapons_carrying_scabbards',   		'carrying_enable_changes_scabs') )
		{
			if ( steelcopy )
			{
				if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'carrying_steel_roach') )
				{
					placeweapons_carrying_steel_roach();
				}
				else if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'carrying_steel_body') )
				{
					placeweapons_carrying_steel_body();
				}
				else
				{
					should_reset_sett = true;
				}
			}
			else
			{
				should_reset_sett = true;
			}
		}
		
		if( thePlayer.GetInventory().IsItemHeld(steelid))
		{	
			if ( !holds_steel )
			{
				//effect_draw_sword( 'steel' ); 
				holds_steel = true;
			}
		}
		else
		{
			if ( holds_steel )
			{
				//effect_sheathe_sword( 'steel' );
				holds_steel = false;
			}
		}
		
		if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'carrying_hide_steel') )
		{
			if ( holds_steel )
			{	
				if ( !steel_scale_set ) 
				{ 
					steelcomp.SetVisible(true); 
					steelcomp.SetScale( Vector ( 1, 1, 1 ) );
					//AddTimer('set_steelcomp_visible', 0.1 );
					if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'vanilla_anima_steel') ) 
					{
						effect_draw_sword( 'steel' ); 
					}
					steel_scale_set = true;
				}
			}
			else 
			{	
				if ( steel_scale_set ) 
				{ 
					 
					steelcomp.SetScale( Vector ( 0, 0, 0 ) );
					//AddTimer('set_steelcomp_invisible', 0.1 );
					//steelcomp.SetVisible(false); 
					if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'vanilla_anima_steel') ) 
					{
						effect_sheathe_sword( 'steel' );
					}
					steel_scale_set = false;
				}
			}
		}
		else
		{
			if ( !steelcomp.IsVisible() 
				&& !theGame.GetEntityByTag( 'steel_sword_on_roach_boatmod' ) 
				&& !theGame.GetEntityByTag('alternate_swords_model') 
				&& !theGame.GetEntityByTag('steel_sword_campfire') ) 
			{ 
				steelcomp.SetScale( Vector ( 1, 1, 1 ) );
				steelcomp.SetVisible(true); 
			}
		}
		
		if ( holds_steel )
		{	
			if ( steelcopycomp.IsVisible() && !cant_hide_steel ) 
			{ 
				steelcopycomp.SetVisible(false); 
			}
		}
		else 
		{	
			if ( !steelcopycomp.IsVisible() 
				&& !theGame.GetEntityByTag( 'steel_sword_on_roach_boatmod' ) 
				&& !theGame.GetEntityByTag('alternate_swords_model') 
				&& !theGame.GetEntityByTag('steel_sword_campfire') ) 
			{ 
				steelcopycomp.SetVisible(true); 
			}
		}
		
		// STEEL SCABBARD
		if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'carrying_hide_steel_scabbard') )
		{
			if ( scabsteelcomp.IsVisible() )
			{
				scabsteelcomp.SetVisible(false); 
			}
		}
		else
		{	
			if ( !scabsteelcomp.IsVisible() )
			{
				scabsteelcomp.SetVisible(true); 
			}
		}
		
		if ( steelscabcopy && !steelscabcopy.HasAttachment() )
		{
			if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'carrying_steel_roach') )
			{
				placeweapons_carrying_steel_roach();
			}
			else
			if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'carrying_steel_body') )
			{
				placeweapons_carrying_steel_body();
			}
		}
		
		
		
		// SILVER SWORD
		if ( 	 Configsw.GetVarValue('weapons_carrying_sword_silver', 		'carrying_enable_changes') 
			  || Configsw.GetVarValue('weapons_carrying_sword_silver_body', 'carrying_enable_changes') 
			  || Configsw.GetVarValue('weapons_carrying_swords_main', 		'carrying_enable_changes_swords') 
			  || Configsw.GetVarValue('weapons_carrying_scabbards',   		'carrying_enable_changes_scabs') )
		{
			if ( silvercopy )
			{
				if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'carrying_silver_roach') )
				{
					placeweapons_carrying_silver_roach();
				}
				else if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'carrying_silver_body') )
				{
					placeweapons_carrying_silver_body();
				}
				else
				{
					should_reset_sett = true;
				}
			}
			else
			{
				should_reset_sett = true;
			}
		}
		
		if( thePlayer.GetInventory().IsItemHeld(silverid))
		{	
			if ( !holds_silver )
			{
				//effect_draw_sword( 'silver' ); 
				holds_silver = true;
			}
		}
		else
		{
			if ( holds_silver )
			{
				//effect_sheathe_sword( 'silver' );
				holds_silver = false;
			}
		}
		
		if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'carrying_hide_silver') )
		{
			if ( holds_silver )
			{	
				if ( !silver_scale_set ) 
				{ 
					silvercomp.SetVisible(true); 
					silvercomp.SetScale( Vector ( 1, 1, 1 ) );
					//AddTimer('set_steelcomp_visible', 0.1 );
					if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'vanilla_anima_silver') ) 
					{
						effect_draw_sword( 'silver' ); 
					}
					silver_scale_set = true;
				}
			}
			else 
			{	
				if ( silver_scale_set ) 
				{ 
					 
					silvercomp.SetScale( Vector ( 0, 0, 0 ) );
					//AddTimer('set_steelcomp_invisible', 0.1 );
					//steelcomp.SetVisible(false); 
					if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'vanilla_anima_silver') ) 
					{
						effect_sheathe_sword( 'silver' );
					}
					silver_scale_set = false;
				}
			}
		}
		else
		{
			if ( !silvercomp.IsVisible() 
				&& !theGame.GetEntityByTag( 'silver_sword_on_roach_boatmod' ) 
				&& !theGame.GetEntityByTag('alternate_swords_model') 
				&& !theGame.GetEntityByTag('silver_sword_campfire') ) 
			{ 
				silvercomp.SetScale( Vector ( 1, 1, 1 ) );
				silvercomp.SetVisible(true); 
			}
		}
		
		if ( holds_silver )
		{	
			if ( silvercopycomp.IsVisible() && !cant_hide_silver ) 
			{ 
				silvercopycomp.SetVisible(false); 
			}
		}
		else 
		{	
			if ( !silvercopycomp.IsVisible() 
				&& !theGame.GetEntityByTag( 'silver_sword_on_roach_boatmod' ) 
				&& !theGame.GetEntityByTag('alternate_swords_model') 
				&& !theGame.GetEntityByTag('silver_sword_campfire') ) 
			{ 
				silvercopycomp.SetVisible(true); 
			}
		}
		
		// SILVER SCABBARD
		if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'carrying_hide_silver_scabbard') )
		{
			if ( scabsilvercomp.IsVisible() )
			{
				scabsilvercomp.SetVisible(false); 
			}
		}
		else
		{	
			if ( !scabsilvercomp.IsVisible() )
			{
				scabsilvercomp.SetVisible(true); 
			}
		}
		
		if ( silverscabcopy && !silverscabcopy.HasAttachment() )
		{
			if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'carrying_silver_roach') )
			{
				placeweapons_carrying_silver_roach();
			}
			else
			if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'carrying_silver_body') )
			{
				placeweapons_carrying_silver_body();
			}
		}
	}
	
	
	
	function placeweapons_carrying_xbow_roach()
	{
		var xbow_roll, xbow_pitch, xbow_yaw 														: Float; 
		var xbow_pos_x,xbow_pos_y,xbow_pos_z   														: Float;
		var xbow_on_roach_position																	: Vector;
		var xbow_on_roach_rotation							 										: EulerAngles;
		
		xbow_dummy = createxbowdummy_weaponscarrying_roach();
		
				xbow_pos_x = 	StringToFloat( Configsw.GetVarValue('weapons_carrying_xbow', 	'xbow_pos_x_carrying'	)); 
				xbow_pos_y = 	StringToFloat( Configsw.GetVarValue('weapons_carrying_xbow', 	'xbow_pos_y_carrying'	)); 
				xbow_pos_z = 	StringToFloat( Configsw.GetVarValue('weapons_carrying_xbow', 	'xbow_pos_z_carrying'	)); 
				xbow_roll  = 	StringToFloat( Configsw.GetVarValue('weapons_carrying_xbow', 	'xbow_roll_carrying'	)); 
				xbow_pitch = 	StringToFloat( Configsw.GetVarValue('weapons_carrying_xbow', 	'xbow_pitch_carrying'	)); 
				xbow_yaw   = 	StringToFloat( Configsw.GetVarValue('weapons_carrying_xbow', 	'xbow_yaw_carrying'		)); 
				
			xbow_on_roach_position.X = 0;             			xbow_on_roach_rotation.Roll = 0;
			xbow_on_roach_position.Y = 0;             			xbow_on_roach_rotation.Pitch = 0;
			xbow_on_roach_position.Z = 0;             			xbow_on_roach_rotation.Yaw = 0;
			
			xbow_on_roach_position.X += xbow_pos_y;            	xbow_on_roach_rotation.Roll += xbow_roll;
			xbow_on_roach_position.Y -= xbow_pos_z;            	xbow_on_roach_rotation.Pitch += xbow_pitch;
			xbow_on_roach_position.Z -= xbow_pos_x;            	xbow_on_roach_rotation.Yaw += xbow_yaw;
			
			xbowcopy.CreateAttachment( xbow_dummy,,xbow_on_roach_position, xbow_on_roach_rotation );
			
		//theGame.witcherLog.AddMessage(" XBOW PLACED "); 
		
		reset_xbow_changes();
	}
	function placeweapons_carrying_xbow_hip()
	{
		var xbow_roll, xbow_pitch, xbow_yaw 														: Float; 
		var xbow_pos_x,xbow_pos_y,xbow_pos_z   														: Float;
		var xbow_on_roach_position																	: Vector;
		var xbow_on_roach_rotation							 										: EulerAngles;
		
		xbow_dummy = createxbowdummy_weaponscarrying_hip();
		
				xbow_pos_x = 	StringToFloat( Configsw.GetVarValue('weapons_carrying_xbow_hip', 	'xbow_hip_pos_x_carrying'	)); 
				xbow_pos_y = 	StringToFloat( Configsw.GetVarValue('weapons_carrying_xbow_hip', 	'xbow_hip_pos_y_carrying'	)); 
				xbow_pos_z = 	StringToFloat( Configsw.GetVarValue('weapons_carrying_xbow_hip', 	'xbow_hip_pos_z_carrying'	)); 
				xbow_roll  = 	StringToFloat( Configsw.GetVarValue('weapons_carrying_xbow_hip', 	'xbow_hip_roll_carrying'	)); 
				xbow_pitch = 	StringToFloat( Configsw.GetVarValue('weapons_carrying_xbow_hip', 	'xbow_hip_pitch_carrying'	)); 
				xbow_yaw   = 	StringToFloat( Configsw.GetVarValue('weapons_carrying_xbow_hip', 	'xbow_hip_yaw_carrying'		)); 
				
			xbow_on_roach_position.X = 0;             			xbow_on_roach_rotation.Roll = 0;
			xbow_on_roach_position.Y = 0;             			xbow_on_roach_rotation.Pitch = 0;
			xbow_on_roach_position.Z = 0;             			xbow_on_roach_rotation.Yaw = 0;
			
			if ( Configsw.GetVarValue('weapons_carrying_xbow_hip', 'carrying_xbow_belt') )
			{
				xbow_on_roach_position.X -= xbow_pos_y;            	xbow_on_roach_rotation.Roll += xbow_roll;
				xbow_on_roach_position.Y -= xbow_pos_z;            	xbow_on_roach_rotation.Pitch += xbow_pitch;
				xbow_on_roach_position.Z += xbow_pos_x;            	xbow_on_roach_rotation.Yaw += xbow_yaw;
			}
			else
			{
				xbow_on_roach_position.X -= xbow_pos_z;            	xbow_on_roach_rotation.Roll += xbow_roll;
				xbow_on_roach_position.Y += xbow_pos_y;            	xbow_on_roach_rotation.Pitch += xbow_pitch;
				xbow_on_roach_position.Z += xbow_pos_x;            	xbow_on_roach_rotation.Yaw += xbow_yaw;
			}
			
			xbowcopy.CreateAttachment( xbow_dummy,,xbow_on_roach_position, xbow_on_roach_rotation );
			
			//theGame.witcherLog.AddMessage(" XBOW PLACED "); 
		
		reset_xbow_changes();
	}
	function reset_xbow_changes()
	{
		Configsw.SetVarValue( 'weapons_carrying_xbow', 		'carrying_enable_changes_xbow', "false" ); 
		Configsw.SetVarValue( 'weapons_carrying_xbow_hip', 	'carrying_enable_changes_xbow', "false" ); 
		Configsw.SetVarValue( 'weapons_carrying_xbow_main', 'carrying_enable_changes_xbow', "false" ); 
	}
	
	
	function placeweapons_carrying_steel_roach()
	{
		var steel_roll, steel_pitch, steel_yaw 														: Float; 
		var steel_pos_x,steel_pos_y,steel_pos_z   													: Float;
		var steel_on_roach_position, steel_scab_on_roach_position									: Vector;
		var steel_on_roach_rotation, steel_scab_on_roach_rotation									: EulerAngles;
		
		steel_dummy = createsteeldummy_weaponscarrying_roach();
		
				steel_pos_x = 	StringToFloat( Configsw.GetVarValue('weapons_carrying_sword_steel', 'steel_pos_x_carrying'	)); 
				steel_pos_y = 	StringToFloat( Configsw.GetVarValue('weapons_carrying_sword_steel', 'steel_pos_y_carrying'	)); 
				steel_pos_z = 	StringToFloat( Configsw.GetVarValue('weapons_carrying_sword_steel', 'steel_pos_z_carrying'	)); 
				steel_roll  = 	StringToFloat( Configsw.GetVarValue('weapons_carrying_sword_steel', 'steel_roll_carrying'	)); 
				steel_pitch = 	StringToFloat( Configsw.GetVarValue('weapons_carrying_sword_steel', 'steel_pitch_carrying'	)); 
				steel_yaw   = 	StringToFloat( Configsw.GetVarValue('weapons_carrying_sword_steel', 'steel_yaw_carrying'	)); 
				
			steel_on_roach_position.X = 0;             				steel_on_roach_rotation.Roll = 0;
			steel_on_roach_position.Y = 0;             				steel_on_roach_rotation.Pitch = 0;
			steel_on_roach_position.Z = 0;             				steel_on_roach_rotation.Yaw = 0;
			
			steel_on_roach_position.X += steel_pos_y;            	steel_on_roach_rotation.Roll += steel_roll;
			steel_on_roach_position.Y -= steel_pos_z;            	steel_on_roach_rotation.Pitch += steel_pitch;
			steel_on_roach_position.Z -= steel_pos_x;            	steel_on_roach_rotation.Yaw += steel_yaw;
			
			steelcopy.BreakAttachment();
			steelcopy.CreateAttachment( steel_dummy,,steel_on_roach_position, steel_on_roach_rotation );
			if ( !steelcopycopy )
			{
				steelcopycopy = (CEntity)theGame.CreateEntity( (CEntityTemplate)LoadResource("dlc\swordonhip\effects\weapons.w2ent",true ), Vector( 0, 0, 0 ) );
			}
			steelcopycopy.BreakAttachment();
			steelcopycopy.CreateAttachment( steel_dummy,,steel_on_roach_position, steel_on_roach_rotation );
			
			if ( steelscabcopy )
			{
				place_steel_scabbard();
			}
		
		should_reset_sett = true;
			
		//theGame.witcherLog.AddMessage(" STEEL PLACED "); 
	}
	function placeweapons_carrying_steel_body()
	{
		var steel_roll, steel_pitch, steel_yaw 														: Float; 
		var steel_pos_x,steel_pos_y,steel_pos_z   													: Float;
		var steel_on_roach_position																	: Vector;
		var steel_on_roach_rotation																	: EulerAngles;
		
		steel_dummy = createsteeldummy_weaponscarrying_body();
		
				steel_pos_x = 	StringToFloat( Configsw.GetVarValue('weapons_carrying_sword_steel_body', 'steel_pos_x_carrying'	)); 
				steel_pos_y = 	StringToFloat( Configsw.GetVarValue('weapons_carrying_sword_steel_body', 'steel_pos_y_carrying'	)); 
				steel_pos_z = 	StringToFloat( Configsw.GetVarValue('weapons_carrying_sword_steel_body', 'steel_pos_z_carrying'	)); 
				steel_roll  = 	StringToFloat( Configsw.GetVarValue('weapons_carrying_sword_steel_body', 'steel_roll_carrying'	)); 
				steel_pitch = 	StringToFloat( Configsw.GetVarValue('weapons_carrying_sword_steel_body', 'steel_pitch_carrying'	)); 
				steel_yaw   = 	StringToFloat( Configsw.GetVarValue('weapons_carrying_sword_steel_body', 'steel_yaw_carrying'	)); 
				
			steel_on_roach_position.X = 0;             				steel_on_roach_rotation.Roll = 0;
			steel_on_roach_position.Y = 0;             				steel_on_roach_rotation.Pitch = 0;
			steel_on_roach_position.Z = 0;             				steel_on_roach_rotation.Yaw = 0;
			
			if ( Configsw.GetVarValue('weapons_carrying_sword_steel_body', 'carrying_steel_onscab') )
			{
				steel_on_roach_position.X += steel_pos_z;            	steel_on_roach_rotation.Roll += steel_roll;
				steel_on_roach_position.Y += steel_pos_y;            	steel_on_roach_rotation.Pitch += steel_pitch;
				steel_on_roach_position.Z -= steel_pos_x;            	steel_on_roach_rotation.Yaw += steel_yaw;
				
			}
			else
			{
				steel_on_roach_position.X -= steel_pos_y;            	steel_on_roach_rotation.Roll += steel_roll;
				steel_on_roach_position.Y -= steel_pos_z;            	steel_on_roach_rotation.Pitch += steel_pitch;
				steel_on_roach_position.Z += steel_pos_x;            	steel_on_roach_rotation.Yaw += steel_yaw;
			}
			
			steelcopy.BreakAttachment();
			steelcopy.CreateAttachment( steel_dummy,,steel_on_roach_position, steel_on_roach_rotation );
			if ( !steelcopycopy )
			{
				steelcopycopy = (CEntity)theGame.CreateEntity( (CEntityTemplate)LoadResource("dlc\swordonhip\effects\weapons.w2ent",true ), Vector( 0, 0, 0 ) );
			}
			steelcopycopy.BreakAttachment();
			steelcopycopy.CreateAttachment( steel_dummy,,steel_on_roach_position, steel_on_roach_rotation );
			
			if ( steelscabcopy )
			{
				place_steel_scabbard();
			}
		
		should_reset_sett = true;
			
		//theGame.witcherLog.AddMessage(" STEEL PLACED "); 
	}
	function place_steel_scabbard()
	{
		var steel_scab_pos_x,steel_scab_pos_y,steel_scab_pos_z  									: Float;
		var steel_scab_roll, steel_scab_pitch, steel_scab_yaw										: Float; 
		var steel_scab_on_roach_position															: Vector;
		var steel_scab_on_roach_rotation															: EulerAngles;
	
		steelscabcopy.BreakAttachment();
	
			steel_scab_pos_x = StringToFloat( Configsw.GetVarValue('weapons_carrying_scabbards', 'steel_scab_pos_x_carrying')); 
			steel_scab_pos_y = StringToFloat( Configsw.GetVarValue('weapons_carrying_scabbards', 'steel_scab_pos_y_carrying')); 
			steel_scab_pos_z = StringToFloat( Configsw.GetVarValue('weapons_carrying_scabbards', 'steel_scab_pos_z_carrying')); 
			steel_scab_roll = StringToFloat( Configsw.GetVarValue('weapons_carrying_scabbards', 'steel_scab_roll_carrying')); 
			steel_scab_pitch = StringToFloat( Configsw.GetVarValue('weapons_carrying_scabbards', 'steel_scab_pitch_carrying')); 
			steel_scab_yaw = StringToFloat( Configsw.GetVarValue('weapons_carrying_scabbards', 'steel_scab_yaw_carrying')); 
	
	
								/*													meshComponent.SetScale( Vector( 1.03, 1.03, 1 ) );
									[weapons_carrying_scabbards]
									steel_scab_pos_x_carrying=0.051
									steel_scab_pos_y_carrying=-1.215
									steel_scab_pos_z_carrying=0.184
									steel_scab_roll_carrying=-0.3
									steel_scab_pitch_carrying=0.2
									steel_scab_yaw_carrying=180
								*/
	
		steel_scab_on_roach_position.X = 0;           				steel_scab_on_roach_rotation.Roll = 0;
		steel_scab_on_roach_position.Y = 0;           				steel_scab_on_roach_rotation.Pitch = 0;
		steel_scab_on_roach_position.Z = 0;           				steel_scab_on_roach_rotation.Yaw = 0;
		
																		//	meshComponent.SetScale( Vector( 1.03, 1.03, 1.03 ) );
		steel_scab_on_roach_position.X += 0.61;       				steel_scab_on_roach_rotation.Roll += -24.3; 
		steel_scab_on_roach_position.Y -= 0.09;       				steel_scab_on_roach_rotation.Pitch += 180;
		steel_scab_on_roach_position.Z -= -1.71;      				steel_scab_on_roach_rotation.Yaw += 14.4 + 0.31;   
		
		
		steel_scab_on_roach_position.X += -1.215;      	steel_scab_on_roach_rotation.Roll += -0.3; 
		steel_scab_on_roach_position.Y += 0.184;      	steel_scab_on_roach_rotation.Pitch += 0.2;
		steel_scab_on_roach_position.Z -= 0.051;      	steel_scab_on_roach_rotation.Yaw += 180;  
	
		steel_scab_on_roach_position.X += steel_scab_pos_y;      	steel_scab_on_roach_rotation.Roll += steel_scab_roll; 
		steel_scab_on_roach_position.Y += steel_scab_pos_z;      	steel_scab_on_roach_rotation.Pitch += steel_scab_pitch;
		steel_scab_on_roach_position.Z -= steel_scab_pos_x;      	steel_scab_on_roach_rotation.Yaw += steel_scab_yaw;  

		//steelscabcopy.CreateAttachment( steelcopy,,steel_scab_on_roach_position, steel_scab_on_roach_rotation );
		steelscabcopy.CreateAttachment( steelcopycopy,,steel_scab_on_roach_position, steel_scab_on_roach_rotation );
	}
	function reset_steel_changes()
	{
		Configsw.SetVarValue( 'weapons_carrying_sword_steel', 		'carrying_enable_changes', 			"false" 	); 
		Configsw.SetVarValue( 'weapons_carrying_swords_main', 		'carrying_enable_changes_swords', 	"false" 	); 
		Configsw.SetVarValue( 'weapons_carrying_scabbards', 		'carrying_enable_changes_scabs', 	"false" 	); 
		Configsw.SetVarValue( 'weapons_carrying_sword_steel_body', 	'carrying_enable_changes', 			"false" 	); 
	}


	function placeweapons_carrying_silver_roach()
	{
		var steel_roll, steel_pitch, steel_yaw 														: Float; 
		var steel_pos_x,steel_pos_y,steel_pos_z   													: Float;
		var steel_on_roach_position, steel_scab_on_roach_position									: Vector;
		var steel_on_roach_rotation, steel_scab_on_roach_rotation									: EulerAngles;
		
		silver_dummy = createsilverdummy_weaponscarrying_roach();
		
				steel_pos_x = 	StringToFloat( Configsw.GetVarValue('weapons_carrying_sword_silver', 'silver_pos_x_carrying'	)); 
				steel_pos_y = 	StringToFloat( Configsw.GetVarValue('weapons_carrying_sword_silver', 'silver_pos_y_carrying'	)); 
				steel_pos_z = 	StringToFloat( Configsw.GetVarValue('weapons_carrying_sword_silver', 'silver_pos_z_carrying'	)); 
				steel_roll  = 	StringToFloat( Configsw.GetVarValue('weapons_carrying_sword_silver', 'silver_roll_carrying'	)); 
				steel_pitch = 	StringToFloat( Configsw.GetVarValue('weapons_carrying_sword_silver', 'silver_pitch_carrying'	)); 
				steel_yaw   = 	StringToFloat( Configsw.GetVarValue('weapons_carrying_sword_silver', 'silver_yaw_carrying'	)); 
				
			steel_on_roach_position.X = 0;             				steel_on_roach_rotation.Roll = 0;
			steel_on_roach_position.Y = 0;             				steel_on_roach_rotation.Pitch = 0;
			steel_on_roach_position.Z = 0;             				steel_on_roach_rotation.Yaw = 0;
			
			steel_on_roach_position.X += steel_pos_y;            	steel_on_roach_rotation.Roll += steel_roll;
			steel_on_roach_position.Y -= steel_pos_z;            	steel_on_roach_rotation.Pitch += steel_pitch;
			steel_on_roach_position.Z -= steel_pos_x;            	steel_on_roach_rotation.Yaw += steel_yaw;
			
			silvercopy.BreakAttachment();
			silvercopy.CreateAttachment( silver_dummy,,steel_on_roach_position, steel_on_roach_rotation );
			if ( !silvercopycopy )
			{
				silvercopycopy = (CEntity)theGame.CreateEntity( (CEntityTemplate)LoadResource("dlc\swordonhip\effects\weapons.w2ent",true ), Vector( 0, 0, 0 ) );
			}
			silvercopycopy.BreakAttachment();
			silvercopycopy.CreateAttachment( silver_dummy,,steel_on_roach_position, steel_on_roach_rotation );
			
			if ( silverscabcopy )
			{
				place_silver_scabbard();
			}
		
		should_reset_sett = true;
			
		//theGame.witcherLog.AddMessage(" SILVER PLACED "); 
	}
	function placeweapons_carrying_silver_body()
	{
		var steel_roll, steel_pitch, steel_yaw 														: Float; 
		var steel_pos_x,steel_pos_y,steel_pos_z   													: Float;
		var steel_on_roach_position																	: Vector;
		var steel_on_roach_rotation																	: EulerAngles;
		
		silver_dummy = createsilverdummy_weaponscarrying_body();
		
				steel_pos_x = 	StringToFloat( Configsw.GetVarValue('weapons_carrying_sword_silver_body', 'silver_pos_x_carrying'	)); 
				steel_pos_y = 	StringToFloat( Configsw.GetVarValue('weapons_carrying_sword_silver_body', 'silver_pos_y_carrying'	)); 
				steel_pos_z = 	StringToFloat( Configsw.GetVarValue('weapons_carrying_sword_silver_body', 'silver_pos_z_carrying'	)); 
				steel_roll  = 	StringToFloat( Configsw.GetVarValue('weapons_carrying_sword_silver_body', 'silver_roll_carrying'	)); 
				steel_pitch = 	StringToFloat( Configsw.GetVarValue('weapons_carrying_sword_silver_body', 'silver_pitch_carrying'	)); 
				steel_yaw   = 	StringToFloat( Configsw.GetVarValue('weapons_carrying_sword_silver_body', 'silver_yaw_carrying'	)); 
				
			steel_on_roach_position.X = 0;             				steel_on_roach_rotation.Roll = 0;
			steel_on_roach_position.Y = 0;             				steel_on_roach_rotation.Pitch = 0;
			steel_on_roach_position.Z = 0;             				steel_on_roach_rotation.Yaw = 0;
			
			if ( Configsw.GetVarValue('weapons_carrying_sword_silver_body', 'carrying_steel_onscab') )
			{
				steel_on_roach_position.X += steel_pos_z;            	steel_on_roach_rotation.Roll += steel_roll;
				steel_on_roach_position.Y += steel_pos_y;            	steel_on_roach_rotation.Pitch += steel_pitch;
				steel_on_roach_position.Z -= steel_pos_x;            	steel_on_roach_rotation.Yaw += steel_yaw;
				
			}
			else
			{
				steel_on_roach_position.X -= steel_pos_y;            	steel_on_roach_rotation.Roll += steel_roll;
				steel_on_roach_position.Y -= steel_pos_z;            	steel_on_roach_rotation.Pitch += steel_pitch;
				steel_on_roach_position.Z += steel_pos_x;            	steel_on_roach_rotation.Yaw += steel_yaw;
			}
			
			silvercopy.BreakAttachment();
			silvercopy.CreateAttachment( silver_dummy,,steel_on_roach_position, steel_on_roach_rotation );
			if ( !silvercopycopy )
			{
				silvercopycopy = (CEntity)theGame.CreateEntity( (CEntityTemplate)LoadResource("dlc\swordonhip\effects\weapons.w2ent",true ), Vector( 0, 0, 0 ) );
			}
			silvercopycopy.BreakAttachment();
			silvercopycopy.CreateAttachment( silver_dummy,,steel_on_roach_position, steel_on_roach_rotation );
			
			if ( silverscabcopy )
			{
				place_silver_scabbard();
			}
		
		should_reset_sett = true;
			
		//theGame.witcherLog.AddMessage(" SILVER PLACED "); 
	}
	function place_silver_scabbard()
	{
		var steel_scab_pos_x,steel_scab_pos_y,steel_scab_pos_z  									: Float;
		var steel_scab_roll, steel_scab_pitch, steel_scab_yaw										: Float; 
		var steel_scab_on_roach_position															: Vector;
		var steel_scab_on_roach_rotation															: EulerAngles;
	
		silverscabcopy.BreakAttachment();
	
			steel_scab_pos_x = StringToFloat( Configsw.GetVarValue('weapons_carrying_scabbards', 'silver_scab_pos_x_carrying')); 
			steel_scab_pos_y = StringToFloat( Configsw.GetVarValue('weapons_carrying_scabbards', 'silver_scab_pos_y_carrying')); 
			steel_scab_pos_z = StringToFloat( Configsw.GetVarValue('weapons_carrying_scabbards', 'silver_scab_pos_z_carrying')); 
			steel_scab_roll = StringToFloat( Configsw.GetVarValue('weapons_carrying_scabbards',  'silver_scab_roll_carrying')); 
			steel_scab_pitch = StringToFloat( Configsw.GetVarValue('weapons_carrying_scabbards', 'silver_scab_pitch_carrying')); 
			steel_scab_yaw = StringToFloat( Configsw.GetVarValue('weapons_carrying_scabbards',   'silver_scab_yaw_carrying')); 
	
	
								/*													meshComponent.SetScale( Vector( 1.03, 1.03, 1 ) );
									[weapons_carrying_scabbards]
									silver_scab_pos_x_carrying=0.045
									silver_scab_pos_y_carrying=-1.262
									silver_scab_pos_z_carrying=-0.022
									silver_scab_roll_carrying=-0.6
									silver_scab_pitch_carrying=-0.3
									silver_scab_yaw_carrying=180
								*/
	
		steel_scab_on_roach_position.X = 0;           				steel_scab_on_roach_rotation.Roll = 0;
		steel_scab_on_roach_position.Y = 0;           				steel_scab_on_roach_rotation.Pitch = 0;
		steel_scab_on_roach_position.Z = 0;           				steel_scab_on_roach_rotation.Yaw = 0;
		
																		//	meshComponent.SetScale( Vector( 1.03, 1.03, 1.03 ) );
		steel_scab_on_roach_position.X += 0.61 + 0.025;       				steel_scab_on_roach_rotation.Roll += -24.3 - 5.5; 
		steel_scab_on_roach_position.Y -= 0.09 - 0.1;       				steel_scab_on_roach_rotation.Pitch += 180 - 1.5;
		steel_scab_on_roach_position.Z -= -1.71 + 0.07;      				steel_scab_on_roach_rotation.Yaw += 14.4 + 4;   
		
		  
		steel_scab_on_roach_position.X += -1.262;      	steel_scab_on_roach_rotation.Roll += -0.6; 
		steel_scab_on_roach_position.Y += -0.022;      	steel_scab_on_roach_rotation.Pitch += -0.3;
		steel_scab_on_roach_position.Z -= 0.045;      	steel_scab_on_roach_rotation.Yaw += 180;  
		
	
		steel_scab_on_roach_position.X += steel_scab_pos_y;      	steel_scab_on_roach_rotation.Roll += steel_scab_roll; 
		steel_scab_on_roach_position.Y += steel_scab_pos_z;      	steel_scab_on_roach_rotation.Pitch += steel_scab_pitch;
		steel_scab_on_roach_position.Z -= steel_scab_pos_x;      	steel_scab_on_roach_rotation.Yaw += steel_scab_yaw;  

		//silverscabcopy.CreateAttachment( silvercopy,,steel_scab_on_roach_position, steel_scab_on_roach_rotation );
		silverscabcopy.CreateAttachment( silvercopycopy,,steel_scab_on_roach_position, steel_scab_on_roach_rotation );
	}
	function reset_silver_changes()
	{
		Configsw.SetVarValue( 'weapons_carrying_sword_silver', 			'carrying_enable_changes', 			"false" 	); 
		Configsw.SetVarValue( 'weapons_carrying_swords_main', 			'carrying_enable_changes_swords', 	"false" 	); 
		Configsw.SetVarValue( 'weapons_carrying_scabbards', 			'carrying_enable_changes_scabs', 	"false" 	); 
		Configsw.SetVarValue( 'weapons_carrying_sword_silver_body', 	'carrying_enable_changes', 			"false" 	); 
	}



	function createxbowdummy_weaponscarrying_roach() : CEntity
	{
		var front_bone  									: Bool;
		var boneIndex 										: int;
		var boneName 										: name;
		var boneRotation									: EulerAngles;
		var bonePosition									: Vector;
		var dummycomp										: CEntity;
		var dummies											: array<CEntity>;
		var i : Int;
		
		theGame.GetEntitiesByTag('dummy_xbow_invmod',dummies);
		
		for(i=0; i<dummies.Size(); i+=1)
		{
			dummies[i].Destroy();
		}
		
		if ( !theGame.GetEntityByTag('dummy_xbow_invmod') )
		{
			
			front_bone = Configsw.GetVarValue('weapons_carrying_xbow', 'carrying_front_bone_xbow');
			
			if ( front_bone )
			{
				boneName = 'spine2';
			}
			else
			{
				boneName = 'spine1';
			}	
			
			boneIndex = thePlayer.GetHorseWithInventory().GetBoneIndex( boneName );	
			thePlayer.GetHorseWithInventory().GetBoneWorldPositionAndRotationByIndex( boneIndex, bonePosition, boneRotation );
			
			dummycomp = (CEntity)theGame.CreateEntity( (CEntityTemplate)LoadResource("dlc\swordonhip\effects\weapons.w2ent",true ), Vector( 0, 0, 0 ) );
			dummycomp.AddTag('dummy_xbow_invmod');
			dummycomp.CreateAttachmentAtBoneWS(thePlayer.GetHorseWithInventory(), boneName, bonePosition, boneRotation );
		}
		
		return dummycomp;
	}
	function createxbowdummy_weaponscarrying_hip() : CEntity
	{
		var front_bone  									: Bool;
		var boneIndex 										: int;
		var boneName 										: name;
		var boneRotation									: EulerAngles;
		var bonePosition									: Vector;
		var dummycomp										: CEntity;
		var dummies											: array<CEntity>;
		var i : Int;
		
		theGame.GetEntitiesByTag('dummy_xbow_invmod',dummies);
		
		for(i=0; i<dummies.Size(); i+=1)
		{
			dummies[i].Destroy();
		}
		
		if ( !theGame.GetEntityByTag('dummy_xbow_invmod') )
		{
			boneName = 'pelvis';
			
			if ( Configsw.GetVarValue('weapons_carrying_xbow_hip', 'carrying_xbow_belt') )
			{
				boneName = 'pelvis';
			}
			else if ( Configsw.GetVarValue('weapons_carrying_xbow_hip', 'carrying_xbow_hip_right') )
			{
				boneName = 'r_thigh';
			}
			else if ( Configsw.GetVarValue('weapons_carrying_xbow_hip', 'carrying_xbow_hip_left') )
			{
				boneName = 'l_thigh';
			}
			
			boneIndex = thePlayer.GetBoneIndex( boneName );	
			thePlayer.GetBoneWorldPositionAndRotationByIndex( boneIndex, bonePosition, boneRotation );
			
			dummycomp = (CEntity)theGame.CreateEntity( (CEntityTemplate)LoadResource("dlc\swordonhip\effects\weapons.w2ent",true ), Vector( 0, 0, 0 ) );
			dummycomp.AddTag('dummy_xbow_invmod');
			dummycomp.CreateAttachmentAtBoneWS(thePlayer, boneName, bonePosition, boneRotation );
		}
		
		return dummycomp;
	}
	
	function createsteeldummy_weaponscarrying_roach() : CEntity
	{
		var front_bone  									: Bool;
		var boneIndex 										: int;
		var boneName 										: name;
		var boneRotation									: EulerAngles;
		var bonePosition									: Vector;
		var dummycomp										: CEntity;
		var dummies											: array<CEntity>;
		var i : Int;
		
		theGame.GetEntitiesByTag('dummy_swords_invmod',dummies);
		
		for(i=0; i<dummies.Size(); i+=1)
		{
			dummies[i].Destroy();
		}
		
		if ( !theGame.GetEntityByTag('dummy_swords_invmod') )
		{
			front_bone = Configsw.GetVarValue('weapons_carrying_sword_steel', 'carrying_front_bone_sword_steel');
			
			if ( front_bone )
			{
				boneName = 'spine2';
			}
			else
			{
				boneName = 'spine1';
			}	
			
			boneIndex = thePlayer.GetHorseWithInventory().GetBoneIndex( boneName );	
			thePlayer.GetHorseWithInventory().GetBoneWorldPositionAndRotationByIndex( boneIndex, bonePosition, boneRotation );
			
			dummycomp = (CEntity)theGame.CreateEntity( (CEntityTemplate)LoadResource("dlc\swordonhip\effects\weapons.w2ent",true ), Vector( 0, 0, 0 ) );
			dummycomp.AddTag('dummy_swords_invmod');
			dummycomp.CreateAttachmentAtBoneWS(thePlayer.GetHorseWithInventory(), boneName, bonePosition, boneRotation );
		}
		
		return dummycomp;
	}
	function createsteeldummy_weaponscarrying_body() : CEntity
	{
		var front_bone  									: Bool;
		var boneIndex 										: int;
		var boneName 										: name;
		var boneRotation									: EulerAngles;
		var bonePosition									: Vector;
		var dummycomp										: CEntity;
		var dummies											: array<CEntity>;
		var i : Int;
		
		theGame.GetEntitiesByTag('dummy_swords_invmod',dummies);
		
		for(i=0; i<dummies.Size(); i+=1)
		{
			dummies[i].Destroy();
		}
		
		if ( !theGame.GetEntityByTag('dummy_swords_invmod') )
		{
			if ( Configsw.GetVarValue('weapons_carrying_sword_steel_body', 'carrying_steel_belt') )
			{
				boneName = 'pelvis';
			
				boneIndex = thePlayer.GetBoneIndex( boneName );	
				thePlayer.GetBoneWorldPositionAndRotationByIndex( boneIndex, bonePosition, boneRotation );
				
				dummycomp = (CEntity)theGame.CreateEntity( (CEntityTemplate)LoadResource("dlc\swordonhip\effects\weapons.w2ent",true ), Vector( 0, 0, 0 ) );
				dummycomp.AddTag('dummy_swords_invmod');
				dummycomp.CreateAttachmentAtBoneWS(thePlayer, boneName, bonePosition, boneRotation );
			}
			else
			if ( Configsw.GetVarValue('weapons_carrying_sword_steel_body', 'carrying_steel_onscab') )
			{
				boneName = 'torso2';
			
				boneIndex = thePlayer.GetBoneIndex( boneName );	
				thePlayer.GetBoneWorldPositionAndRotationByIndex( boneIndex, bonePosition, boneRotation );
				
				dummycomp = (CEntity)theGame.CreateEntity( (CEntityTemplate)LoadResource("dlc\swordonhip\effects\weapons.w2ent",true ), Vector( 0, 0, 0 ) );
				dummycomp.AddTag('dummy_swords_invmod');
				dummycomp.CreateAttachmentAtBoneWS(thePlayer, boneName, bonePosition, boneRotation );
			}
			else
			if ( Configsw.GetVarValue('weapons_carrying_sword_steel_body', 'carrying_steel_scabslot') )
			{
				dummycomp = (CEntity)theGame.CreateEntity( (CEntityTemplate)LoadResource("dlc\swordonhip\effects\weapons.w2ent",true ), Vector( 0, 0, 0 ) );
				dummycomp.AddTag('dummy_swords_invmod');
				dummycomp.CreateAttachment(thePlayer, 'steel_sword_back_slot' );
			}
		}
		
		return dummycomp;
	}
	
	function createsilverdummy_weaponscarrying_roach() : CEntity
	{
		var front_bone  									: Bool;
		var boneIndex 										: int;
		var boneName 										: name;
		var boneRotation									: EulerAngles;
		var bonePosition									: Vector;
		var dummycomp										: CEntity;
		var dummies											: array<CEntity>;
		var i : Int;
		
		theGame.GetEntitiesByTag('dummy_swords_invmod_silver',dummies);
		
		for(i=0; i<dummies.Size(); i+=1)
		{
			dummies[i].Destroy();
		}
		
		if ( !theGame.GetEntityByTag('dummy_swords_invmod_silver') )
		{
			front_bone = Configsw.GetVarValue('weapons_carrying_sword_silver', 'carrying_front_bone_sword_steel');
			
			if ( front_bone )
			{
				boneName = 'spine2';
			}
			else
			{
				boneName = 'spine1';
			}	
			
			boneIndex = thePlayer.GetHorseWithInventory().GetBoneIndex( boneName );	
			thePlayer.GetHorseWithInventory().GetBoneWorldPositionAndRotationByIndex( boneIndex, bonePosition, boneRotation );
			
			dummycomp = (CEntity)theGame.CreateEntity( (CEntityTemplate)LoadResource("dlc\swordonhip\effects\weapons.w2ent",true ), Vector( 0, 0, 0 ) );
			dummycomp.AddTag('dummy_swords_invmod_silver');
			dummycomp.CreateAttachmentAtBoneWS(thePlayer.GetHorseWithInventory(), boneName, bonePosition, boneRotation );
		}
		
		return dummycomp;
	}
	function createsilverdummy_weaponscarrying_body() : CEntity
	{
		var front_bone  									: Bool;
		var boneIndex 										: int;
		var boneName 										: name;
		var boneRotation									: EulerAngles;
		var bonePosition									: Vector;
		var dummycomp										: CEntity;
		var dummies											: array<CEntity>;
		var i : Int;
		
		theGame.GetEntitiesByTag('dummy_swords_invmod_silver',dummies);
		
		for(i=0; i<dummies.Size(); i+=1)
		{
			dummies[i].Destroy();
		}
		
		if ( !theGame.GetEntityByTag('dummy_swords_invmod_silver') )
		{
			if ( Configsw.GetVarValue('weapons_carrying_sword_silver_body', 'carrying_steel_belt') )
			{
				boneName = 'pelvis';
			
				boneIndex = thePlayer.GetBoneIndex( boneName );	
				thePlayer.GetBoneWorldPositionAndRotationByIndex( boneIndex, bonePosition, boneRotation );
				
				dummycomp = (CEntity)theGame.CreateEntity( (CEntityTemplate)LoadResource("dlc\swordonhip\effects\weapons.w2ent",true ), Vector( 0, 0, 0 ) );
				dummycomp.AddTag('dummy_swords_invmod_silver');
				dummycomp.CreateAttachmentAtBoneWS(thePlayer, boneName, bonePosition, boneRotation );
			}
			else
			if ( Configsw.GetVarValue('weapons_carrying_sword_silver_body', 'carrying_steel_onscab') )
			{
				boneName = 'torso2';
			
				boneIndex = thePlayer.GetBoneIndex( boneName );	
				thePlayer.GetBoneWorldPositionAndRotationByIndex( boneIndex, bonePosition, boneRotation );
				
				dummycomp = (CEntity)theGame.CreateEntity( (CEntityTemplate)LoadResource("dlc\swordonhip\effects\weapons.w2ent",true ), Vector( 0, 0, 0 ) );
				dummycomp.AddTag('dummy_swords_invmod_silver');
				dummycomp.CreateAttachmentAtBoneWS(thePlayer, boneName, bonePosition, boneRotation );
			}
			else
			if ( Configsw.GetVarValue('weapons_carrying_sword_silver_body', 'carrying_steel_scabslot') )
			{
				dummycomp = (CEntity)theGame.CreateEntity( (CEntityTemplate)LoadResource("dlc\swordonhip\effects\weapons.w2ent",true ), Vector( 0, 0, 0 ) );
				dummycomp.AddTag('dummy_swords_invmod_silver');
				dummycomp.CreateAttachment(thePlayer, 'steel_sword_back_slot' );
			}
		}
		
		return dummycomp;
	}
	
	
	function effect_xbow_draw_carrying( optional un_draw : bool )
	{
		var Visual_Effect															: Bool;
		var eff																		: CEntity;
		var Config 																	: CInGameConfigWrapper;
		var n																		: Float;
		
		if ( Configsw.GetVarValue('weapons_carrying_xbow_main', 'visual_effect_xbow') )
		{
			eff = theGame.CreateEntity( (CEntityTemplate) LoadResource( "dlc\swordonhip\effects\weapons.w2ent",true ), thePlayer.GetWorldPosition() );
			eff.CreateAttachment( thePlayer,'l_weapon',Vector( 0, 0, 0.15f ) );
			eff.PlayEffect('xbow_effect_hand');
			//effect.StopAllEffectsAfter(0.6);
			eff.StopAllEffects();
			eff.DestroyAfter(2);
			
			
			if ( un_draw && ( Configsw.GetVarValue('weapons_carrying_xbow_main', 'xbow_on_roach') 
				|| ( !Configsw.GetVarValue('weapons_carrying_xbow_main', 'xbow_on_roach') && !Configsw.GetVarValue('weapons_carrying_xbow_main', 'xbow_on_hip') ) ) )
 			{
				eff = theGame.CreateEntity( (CEntityTemplate) LoadResource( "dlc\swordonhip\effects\weapons.w2ent",true ), thePlayer.GetWorldPosition() );
				eff.CreateAttachment( thePlayer, 'l_weapon', Vector( 0, 0, 0 ) );
				eff.PlayEffect('sword_effect');
				//eff.BreakAttachment();
				eff.StopAllEffects();
				eff.DestroyAfter(2);
			}
			
			if ( xbowcopy )
			{
				for( n=-0.1; n<=0.3; n+=0.1 )
				{	
					eff = theGame.CreateEntity( (CEntityTemplate) LoadResource( "dlc\swordonhip\effects\weapons.w2ent",true ), thePlayer.GetWorldPosition() );
					eff.CreateAttachment( xbowcopy,,Vector( 0, 0, 1*n ));
					eff.PlayEffect('sword_effect');
					eff.StopAllEffectsAfter(0.6);
					eff.DestroyAfter(2);
				}
			}
			if ( !un_draw )
			{
				for( n=-0.1; n<=0.3; n+=0.1 )
				{	
					eff = theGame.CreateEntity( (CEntityTemplate) LoadResource( "dlc\swordonhip\effects\weapons.w2ent",true ), thePlayer.GetWorldPosition() );
					eff.CreateAttachment( xbow,,Vector( 0, 0, 1*n ));
					eff.PlayEffect('sword_effect');
					eff.StopAllEffects();
					eff.DestroyAfter(2);
				}
			}
		}
	}
	
	function effect_sheathe_sword( sword : name, optional left_hand_effect : bool )
	{
		var effect 																: CEntity;
		var n																	: Float;
		var comp 																: CMeshComponent;
		
		if ( sword == 'silver' )
		{
			if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'visual_effect_silver') )
			{
				if( left_hand_effect )
				{
					thePlayer.PlayEffect('generic_spell_lh');
					thePlayer.StopEffect('generic_spell_lh');	
				}
				else
				{
					effect = theGame.CreateEntity( (CEntityTemplate) LoadResource( "dlc\swordonhip\effects\weapons.w2ent",true ), thePlayer.GetWorldPosition() );
					effect.CreateAttachment( thePlayer,'r_weapon',Vector( 0, 0, 0.15f ) );
					effect.PlayEffect('xbow_effect_hand');
					effect.StopAllEffects();
					effect.DestroyAfter(2);
				}
				
				for( n=-0.2; n<=1; n+=0.1 )
				{	
					effect = theGame.CreateEntity( (CEntityTemplate) LoadResource( "dlc\swordonhip\effects\weapons.w2ent",true ), thePlayer.GetWorldPosition() );
					//effect.CreateAttachment( thePlayer,'r_weapon',Vector( 0, 0, 1*n ));
					
					if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'alternate_anima_silver') && !thePlayer.IsUsingHorse() )
					{
						effect.CreateAttachment( thePlayer,'r_weapon',Vector( 0, 0, 1*n ) );
					}
					else
					{
						effect.CreateAttachment( swordsilver,,Vector( 0, 0, 1*n ) );
					}
					
					if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'alternate_anima_silver') && thePlayer.IsUsingHorse() )
					{
						effect.BreakAttachment();
					}
					
					if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'carrying_hide_silver') && !Configsw.GetVarValue('weapons_carrying_swords_main', 'alternate_anima_silver') )
					{
						effect.BreakAttachment();
					}
					
					effect.PlayEffect('sword_effect');
					effect.StopAllEffectsAfter(0.5);
					effect.DestroyAfter(2);
				}
				
				if ( silvercopy )
				{
					for( n=-0.2; n<=1; n+=0.1 )
					{	
						effect = theGame.CreateEntity( (CEntityTemplate) LoadResource( "dlc\swordonhip\effects\weapons.w2ent",true ), thePlayer.GetWorldPosition() );
						effect.CreateAttachment( silvercopy,,Vector( 0, 0, 1*n ));
						effect.PlayEffect('sword_effect');
						effect.StopAllEffectsAfter(0.5);
						effect.DestroyAfter(2);
					}
				}
			}
		}
		if ( sword == 'steel' )
		{
			if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'visual_effect_steel') )
			{
				if( left_hand_effect )
				{
					thePlayer.PlayEffect('generic_spell_lh');
					thePlayer.StopEffect('generic_spell_lh');	
				}
				else
				{
					effect = theGame.CreateEntity( (CEntityTemplate) LoadResource( "dlc\swordonhip\effects\weapons.w2ent",true ), thePlayer.GetWorldPosition() );
					effect.CreateAttachment( thePlayer,'r_weapon',Vector( 0, 0, 0.15f ) );
					effect.PlayEffect('xbow_effect_hand');
					effect.StopAllEffects();
					effect.DestroyAfter(2);
				}
				
				for( n=-0.2; n<=1; n+=0.1 )
				{	
					effect = theGame.CreateEntity( (CEntityTemplate) LoadResource( "dlc\swordonhip\effects\weapons.w2ent",true ), thePlayer.GetWorldPosition() );
					//effect.CreateAttachment( thePlayer,'r_weapon',Vector( 0, 0, 1*n ));
					
					if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'alternate_anima_steel') && !thePlayer.IsUsingHorse() )
					{
						effect.CreateAttachment( thePlayer,'r_weapon',Vector( 0, 0, 1*n ) );
					}
					else
					{
						effect.CreateAttachment( swordsteel,,Vector( 0, 0, 1*n ) );
					}
					
					if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'alternate_anima_steel') && thePlayer.IsUsingHorse() )
					{
						effect.BreakAttachment();
					}
					
					if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'carrying_hide_steel') && !Configsw.GetVarValue('weapons_carrying_swords_main', 'alternate_anima_steel') )
					{
						effect.BreakAttachment();
					}
					effect.PlayEffect('sword_effect');
					effect.StopAllEffectsAfter(0.5);
					effect.DestroyAfter(2);
				}
				
				if ( steelcopy )
				{
					for( n=-0.2; n<=1; n+=0.1 )
					{	
						effect = theGame.CreateEntity( (CEntityTemplate) LoadResource( "dlc\swordonhip\effects\weapons.w2ent",true ), thePlayer.GetWorldPosition() );
						effect.CreateAttachment( steelcopy,,Vector( 0, 0, 1*n ));
						effect.PlayEffect('sword_effect');
						effect.StopAllEffectsAfter(0.5);
						effect.DestroyAfter(2);
					}
				}
			}
		}
	}
	
	function effect_draw_sword( sword : name, optional left_hand_effect : bool )
	{
		var effect 															: CEntity;
		var n																: Float;
		var comp 															: CMeshComponent;
		
		if ( sword == 'steel' )
		{
			if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'visual_effect_steel') )
			{
				if( left_hand_effect )
				{
					thePlayer.PlayEffect('generic_spell_lh');
					thePlayer.StopEffect('generic_spell_lh');	
				}
				else
				{
					effect = theGame.CreateEntity( (CEntityTemplate) LoadResource( "dlc\swordonhip\effects\weapons.w2ent",true ), thePlayer.GetWorldPosition() );
					effect.CreateAttachment( thePlayer,'r_weapon',Vector( 0, 0, 0.15f ) );
					effect.PlayEffect('xbow_effect_hand');
					effect.StopAllEffectsAfter(0.5);
					effect.DestroyAfter(2);
				}
				
				for( n=-0.2; n<=1; n+=0.1 )
				{	
					effect = theGame.CreateEntity( (CEntityTemplate) LoadResource( "dlc\swordonhip\effects\weapons.w2ent",true ), thePlayer.GetWorldPosition() );
					effect.CreateAttachment( thePlayer,'r_weapon',Vector( 0, 0, 1*n ));
					effect.PlayEffect('sword_effect');
					effect.StopAllEffectsAfter(0.5);
					effect.DestroyAfter(2);
				}
				
				if ( steelcopy )
				{
					for( n=-0.2; n<=1; n+=0.1 )
					{	
						effect = theGame.CreateEntity( (CEntityTemplate) LoadResource( "dlc\swordonhip\effects\weapons.w2ent",true ), thePlayer.GetWorldPosition() );
						effect.CreateAttachment( steelcopy,,Vector( 0, 0, 1*n ));
						effect.PlayEffect('sword_effect');
						effect.StopAllEffectsAfter(0.5);
						effect.DestroyAfter(2);
					}
				}
			}
		}
		else
		{
			if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'visual_effect_silver') )
			{
				if( left_hand_effect )
				{
					thePlayer.PlayEffect('generic_spell_lh');
					thePlayer.StopEffect('generic_spell_lh');	
				}
				else
				{
					effect = theGame.CreateEntity( (CEntityTemplate) LoadResource( "dlc\swordonhip\effects\weapons.w2ent",true ), thePlayer.GetWorldPosition() );
					effect.CreateAttachment( thePlayer,'r_weapon',Vector( 0, 0, 0.15f ) );
					effect.PlayEffect('xbow_effect_hand');
					effect.StopAllEffectsAfter(0.5);
					effect.DestroyAfter(2);
				}
				
				for( n=-0.2; n<=1; n+=0.1 )
				{	
					effect = theGame.CreateEntity( (CEntityTemplate) LoadResource( "dlc\swordonhip\effects\weapons.w2ent",true ), thePlayer.GetWorldPosition() );
					effect.CreateAttachment( thePlayer,'r_weapon',Vector( 0, 0, 1*n ));
					effect.PlayEffect('sword_effect');
					effect.StopAllEffectsAfter(0.5);
					effect.DestroyAfter(2);
				}
				
				if ( silvercopy )
				{
					for( n=-0.2; n<=1; n+=0.1 )
					{	
						effect = theGame.CreateEntity( (CEntityTemplate) LoadResource( "dlc\swordonhip\effects\weapons.w2ent",true ), thePlayer.GetWorldPosition() );
						effect.CreateAttachment( silvercopy,,Vector( 0, 0, 1*n ));
						effect.PlayEffect('sword_effect');
						effect.StopAllEffectsAfter(0.5);
						effect.DestroyAfter(2);
					}
				}
			}
		}
	}
	
	function Check_Xbow_Carrrying()
	{
		var xbow_temp               : CEntity;
		
		if ( thePlayer.GetInventory().GetItemEquippedOnSlot(EES_RangedWeapon, xid) )
		{	
			xbow_temp = thePlayer.GetInventory().GetItemEntityUnsafe(xid);	
		}
		else 
		{ 
			if ( xbowcopy )
			{
				xbowcopy.Destroy(); 
			}
			if ( xbow_dummy )
			{
				xbow_dummy.Destroy(); 
			}
		}
		
		if ( xbow.GetReadableName() != xbow_temp.GetReadableName() )
		{
			xbow = xbow_temp;
			if ( xbowcopy )
			{
				if ( xbowcopy )
				{
					xbowcopy.Destroy(); 
				}
				if ( xbow_dummy )
				{
					xbow_dummy.Destroy(); 
				}
			}
		}
		
		if ( Configsw.GetVarValue('weapons_carrying_xbow_main', 'xbow_on_roach') )
		{
			if ( xbow )
			{
				if ( VecDistance( xbowcopy.GetWorldPosition(), thePlayer.GetHorseWithInventory().GetWorldPosition() ) > 5.f )
				{ 
					if ( xbowcopy )
					{
						xbowcopy.Destroy(); 
					}
					if ( xbow_dummy )
					{
						xbow_dummy.Destroy(); 
					}
					//theGame.witcherLog.AddMessage("XBOW COPY DESTROYED, ROACH ELSEWHERE"); 
				}
				
				if ( !thePlayer.GetHorseWithInventory() )
				{
					if ( xbowcopy )
					{
						xbowcopy.Destroy(); 
					}
					if ( xbow_dummy )
					{
						xbow_dummy.Destroy(); 
					}
					//theGame.witcherLog.AddMessage("XBOW COPY DESTROYED, NO ROACH"); 
				}
				
				if ( !xbow_dummy )
				{
					xbow_dummy = createxbowdummy_weaponscarrying_roach();
				}
				
				if ( !xbowcopy )
				{
					xbowcopy = (CEntity)theGame.CreateEntity( (CEntityTemplate)LoadResource(xbow.GetReadableName(), true ), Vector( 0, 0, 0 ) );
					xbowcopy.AddTag('xbow_on_roach_invmod');	
					xbowcopycomp = (CMeshComponent)xbowcopy.GetComponentByClassName( 'CMeshComponent' );
					
					placeweapons_carrying_xbow_roach();
				}
			}
		}
		else
		if ( Configsw.GetVarValue('weapons_carrying_xbow_main', 'xbow_on_hip') )
		{
			if ( xbow )
			{
				if ( VecDistance( xbowcopy.GetWorldPosition(), thePlayer.GetWorldPosition() ) > 5.f && !thePlayer.GetInventory().IsItemHeld(xid) )
				{ 
					if ( xbowcopy )
					{
						xbowcopy.Destroy(); 
					}
					if ( xbow_dummy )
					{
						xbow_dummy.Destroy(); 
					}
					//theGame.witcherLog.AddMessage("XBOW COPY DESTROYED, PLAYER ELSEWHERE"); 
				}
				
				if ( !xbow_dummy )
				{
					xbow_dummy = createxbowdummy_weaponscarrying_hip();
				}
				
				if ( !xbowcopy )
				{
					xbowcopy = (CEntity)theGame.CreateEntity( (CEntityTemplate)LoadResource(xbow.GetReadableName(), true ), Vector( 0, 0, 0 ) );
					xbowcopy.AddTag('xbow_on_roach_invmod');	
					xbowcopycomp = (CMeshComponent)xbowcopy.GetComponentByClassName( 'CMeshComponent' );
					
					placeweapons_carrying_xbow_hip();
				}
			}
		}
		else
		{	
			if ( xbowcopy )
			{
				xbowcopy.Destroy(); 
			}
			if ( xbow_dummy )
			{
				xbow_dummy.Destroy(); 
			}
		}
	}
	
	function Check_Steel_Carrrying()
	{
		var swordsteel_temp         : CEntity;
		
		if ( thePlayer.GetInventory().GetItemEquippedOnSlot(EES_SteelSword, steelid) )
		{
			swordsteel_temp = thePlayer.GetInventory().GetItemEntityUnsafe(steelid);
			steelcomp = (CDrawableComponent)((thePlayer.GetInventory().GetItemEntityUnsafe(steelid)).GetMeshComponent());
			//swordst = (CWitcherSword)thePlayer.GetInventory().GetItemEntityUnsafe( steelid );
		}
		else 
		{ 
			if ( steelcopy )
			{
				steelcopy.Destroy(); 
			}
			if ( steelcopycopy )
			{
				steelcopycopy.Destroy(); 
			}
			if ( steel_dummy )
			{
				steel_dummy.Destroy(); 
			}
			if ( steelscabcopy )
			{
				steelscabcopy.Destroy(); 
			}
			if ( scabsteelcomp )
			{
				scabsteelcomp = NULL; 
			}
			if ( steelcopycomp )
			{
				steelcopycomp = NULL; 
			}
		}
		
		if ( swordsteel.GetReadableName() != swordsteel_temp.GetReadableName() )
		{
			//theGame.witcherLog.AddMessage("swordsteel.GetReadableName() != swordsteel_temp.GetReadableName()"); 
			swordsteel = swordsteel_temp;
		
			if ( steelcopy )
			{
				steelcopy.Destroy(); 
			}
			if ( steelcopycopy )
			{
				steelcopycopy.Destroy(); 
			}
			if ( steel_dummy )
			{
				steel_dummy.Destroy(); 
			}
			if ( steelscabcopy )
			{
				steelscabcopy.Destroy(); 
			}
			if ( scabsteelcomp )
			{
				scabsteelcomp = NULL; 
			}
			if ( steelcopycomp )
			{
				steelcopycomp = NULL; 
			}
		}
		
		if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'carrying_steel_roach') )
		{
			if ( swordsteel )
			{
				if ( VecDistance( steelcopy.GetWorldPosition(), thePlayer.GetHorseWithInventory().GetWorldPosition() ) > 5.f )
				{ 
					if ( steelcopy )
					{
						steelcopy.Destroy(); 
					}
					if ( steel_dummy )
					{
						steel_dummy.Destroy(); 
					}
					if ( steelscabcopy )
					{
						steelscabcopy.Destroy(); 
					}
					//theGame.witcherLog.AddMessage("STEEL COPY DESTROYED, ROACH ELSEWHERE"); 
				}
				
				if ( !thePlayer.GetHorseWithInventory() )
				{
					if ( steelcopy )
					{
						steelcopy.Destroy(); 
					}
					if ( steel_dummy )
					{
						steel_dummy.Destroy(); 
					}
					if ( steelscabcopy )
					{
						steelscabcopy.Destroy(); 
					}
					
					//theGame.witcherLog.AddMessage("STEEL COPY DESTROYED, NO ROACH"); 
				}
				
				if ( !steel_dummy )
				{
					steel_dummy = createsteeldummy_weaponscarrying_roach();
				}
			
				if ( !steelcopy )
				{
					steelcopy = (CEntity)theGame.CreateEntity( (CEntityTemplate)LoadResource(swordsteel.GetReadableName(), true ), Vector( 0, 0, 0 ) );
					steelcopy.AddTag('steel_sword_on_roach_invmod');	
					
					placeweapons_carrying_steel_roach();
				}
				
				if ( !steelcopycomp )
				{
					steelcopycomp = (CMeshComponent)steelcopy.GetComponentByClassName( 'CMeshComponent' );
				}
			}
		}
		else
		if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'carrying_steel_body') )
		{
			if ( swordsteel )
			{
				if ( VecDistance( steelcopy.GetWorldPosition(), thePlayer.GetWorldPosition() ) > 5.f )
				{ 
					if ( steelcopy )
					{
						steelcopy.Destroy(); 
					}
					if ( steelcopycopy )
					{
						steelcopycopy.Destroy(); 
					}
					if ( steel_dummy )
					{
						steel_dummy.Destroy(); 
					}
					if ( steelscabcopy )
					{
						steelscabcopy.Destroy(); 
					}
					//theGame.witcherLog.AddMessage("STEEL COPY DESTROYED, PLAYER ELSEWHERE"); 
				}
				
				if ( !steel_dummy )
				{
					steel_dummy = createsteeldummy_weaponscarrying_body();
				}
			
				if ( !steelcopy )
				{
					steelcopy = (CEntity)theGame.CreateEntity( (CEntityTemplate)LoadResource(swordsteel.GetReadableName(), true ), Vector( 0, 0, 0 ) );
					steelcopy.AddTag('steel_sword_on_roach_invmod');	
					
					placeweapons_carrying_steel_body();
				}
				
				if ( !steelcopycomp )
				{
					steelcopycomp = (CMeshComponent)steelcopy.GetComponentByClassName( 'CMeshComponent' );
				}
			}
		}
		else
		{
			if ( steelcopy )
			{
				steelcopy.Destroy(); 
			}
			if ( steelcopycopy )
			{
				steelcopycopy.Destroy(); 
			}
			if ( steel_dummy )
			{
				steel_dummy.Destroy(); 
			}
			if ( steelscabcopy )
			{
				steelscabcopy.Destroy(); 
			}
			if ( steelcopycomp )
			{
				steelcopycomp = NULL; 
			}
		}
			
		// steel scab
		if ( swordsteel )
		{
			if( !thePlayer.GetInventory().IsItemMounted(steelid) && !thePlayer.GetInventory().IsItemHeld(steelid) )  
			{  
				thePlayer.GetInventory().MountItem( steelid, false, false );  
				//theGame.witcherLog.AddMessage("mount back");
			}
		
			if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'carrying_steel_scab') || Configsw.GetVarValue('weapons_carrying_swords_main', 'carrying_hide_steel_scabbard') )
			{
				thePlayer.GetInventory().GetAllItems(scabbards);	
				for(sw=0; sw<scabbards.Size(); sw+=1)
				{
					if ( thePlayer.GetInventory().GetItemCategory(scabbards[sw]) == 'steel_scabbards' )
					{
						if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'carrying_steel_scab') )
						{
							if ( !steelscabcopy && steelcopy )
							{
								steelscabcopy = (CEntity)theGame.CreateEntity( (CEntityTemplate)LoadResource(
								thePlayer.GetInventory().GetItemEntityUnsafe(scabbards[sw]).GetReadableName(),true ), thePlayer.GetWorldPosition()  );
								meshComponent = ( CMeshComponent ) steelscabcopy.GetComponentByClassName( 'CMeshComponent' );
								meshComponent.SetScale( Vector( 1.03, 1.03, 1 ) );
								steelscabcopy.AddTag('steel_scab_on_roach_invmod');
							}
						}
						
						if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'carrying_hide_steel_scabbard') )
						{
							if ( !scabsteelcomp )
							{
								scabsteelcomp = (CDrawableComponent)((thePlayer.GetInventory().GetItemEntityUnsafe(scabbards[sw])).GetMeshComponent());
							}
						}
					}
				}
			}
			
			if ( !Configsw.GetVarValue('weapons_carrying_swords_main', 'carrying_steel_scab') )
			{
				if ( steelscabcopy )
				{
					steelscabcopy.Destroy(); 
				}
			}
			
		}
		else
		{
			if ( steelscabcopy )
			{
				steelscabcopy.Destroy(); 
			}
			if ( scabsteelcomp )
			{
				scabsteelcomp = NULL; 
			}
		}
	}
	
	function Check_Silver_Carrrying()
	{
		var swordsilver_temp         : CEntity;
		
		if ( thePlayer.GetInventory().GetItemEquippedOnSlot(EES_SilverSword, silverid) )
		{
			swordsilver_temp = thePlayer.GetInventory().GetItemEntityUnsafe(silverid);
			silvercomp = (CDrawableComponent)((thePlayer.GetInventory().GetItemEntityUnsafe(silverid)).GetMeshComponent());
		}
		else 
		{ 
			if ( silvercopy )
			{
				silvercopy.Destroy(); 
			}
			if ( silvercopycopy )
			{
				silvercopycopy.Destroy(); 
			}
			if ( silver_dummy )
			{
				silver_dummy.Destroy(); 
			}
			if ( silverscabcopy )
			{
				silverscabcopy.Destroy(); 
			}
			if ( scabsilvercomp )
			{
				scabsilvercomp = NULL; 
			}
			if ( silvercopycomp )
			{
				silvercopycomp = NULL; 
			}
		}
		if ( swordsilver.GetReadableName() != swordsilver_temp.GetReadableName() )
		{
			//theGame.witcherLog.AddMessage("swordsilver.GetReadableName() != swordsilver_temp.GetReadableName()"); 
			swordsilver = swordsilver_temp;
		
			if ( silvercopy )
			{
				silvercopy.Destroy(); 
			}
			if ( silvercopycopy )
			{
				silvercopycopy.Destroy(); 
			}
			if ( silver_dummy )
			{
				silver_dummy.Destroy(); 
			}
			if ( silverscabcopy )
			{
				silverscabcopy.Destroy(); 
			}
			if ( scabsilvercomp )
			{
				scabsilvercomp = NULL; 
			}
			if ( silvercopycomp )
			{
				silvercopycomp = NULL; 
			}
		}
		if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'carrying_silver_roach') )
		{
			if ( swordsilver )
			{
				if ( VecDistance( silvercopy.GetWorldPosition(), thePlayer.GetHorseWithInventory().GetWorldPosition() ) > 5.f )
				{ 
					if ( silvercopy )
					{
						silvercopy.Destroy(); 
					}
					if ( silver_dummy )
					{
						silver_dummy.Destroy(); 
					}
					if ( silverscabcopy )
					{
						silverscabcopy.Destroy(); 
					}
					//theGame.witcherLog.AddMessage("SILVER COPY DESTROYED, ROACH ELSEWHERE"); 
				}
				
				if ( !thePlayer.GetHorseWithInventory() )
				{
					if ( silvercopy )
					{
						silvercopy.Destroy(); 
					}
					if ( silver_dummy )
					{
						silver_dummy.Destroy(); 
					}
					if ( silverscabcopy )
					{
						silverscabcopy.Destroy(); 
					}
					
					//theGame.witcherLog.AddMessage("SILVER COPY DESTROYED, NO ROACH"); 
				}
				
				if ( !silver_dummy )
				{
					silver_dummy = createsilverdummy_weaponscarrying_roach();
				}
			
				if ( !silvercopy )
				{
					silvercopy = (CEntity)theGame.CreateEntity( (CEntityTemplate)LoadResource(swordsilver.GetReadableName(), true ), Vector( 0, 0, 0 ) );
					silvercopy.AddTag('silver_sword_on_roach_invmod');	
					
					placeweapons_carrying_silver_roach();
				}
				
				if ( !silvercopycomp )
				{
					silvercopycomp = (CMeshComponent)silvercopy.GetComponentByClassName( 'CMeshComponent' );
				}
			}
		}
		else
		if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'carrying_silver_body') )
		{
			if ( swordsilver )
			{
				if ( VecDistance( silvercopy.GetWorldPosition(), thePlayer.GetWorldPosition() ) > 5.f )
				{ 
					if ( silvercopy )
					{
						silvercopy.Destroy(); 
					}
					if ( silvercopycopy )
					{
						silvercopycopy.Destroy(); 
					}
					if ( silver_dummy )
					{
						silver_dummy.Destroy(); 
					}
					if ( silverscabcopy )
					{
						silverscabcopy.Destroy(); 
					}
					//theGame.witcherLog.AddMessage("SILVER COPY DESTROYED, PLAYER ELSEWHERE"); 
				}
				
				if ( !silver_dummy )
				{
					silver_dummy = createsilverdummy_weaponscarrying_body();
				}
			
				if ( !silvercopy )
				{
					silvercopy = (CEntity)theGame.CreateEntity( (CEntityTemplate)LoadResource(swordsilver.GetReadableName(), true ), Vector( 0, 0, 0 ) );
					silvercopy.AddTag('silver_sword_on_roach_invmod');	
					
					placeweapons_carrying_silver_body();
				}
				
				if ( !silvercopycomp )
				{
					silvercopycomp = (CMeshComponent)silvercopy.GetComponentByClassName( 'CMeshComponent' );
				}
			}
		}
		else
		{
			if ( silvercopy )
			{
				silvercopy.Destroy(); 
			}
			if ( silvercopycopy )
			{
				silvercopycopy.Destroy(); 
			}
			if ( silver_dummy )
			{
				silver_dummy.Destroy(); 
			}
			if ( silverscabcopy )
			{
				silverscabcopy.Destroy(); 
			}
			if ( silvercopycomp )
			{
				silvercopycomp = NULL; 
			}
		}
		// silver scab
		if ( swordsilver )
		{
			
			if( !thePlayer.GetInventory().IsItemMounted(silverid) && !thePlayer.GetInventory().IsItemHeld(silverid) )  
			{  
				thePlayer.GetInventory().MountItem( silverid, false, false );  
				//theGame.witcherLog.AddMessage("mount back silver");
			}
		
			if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'carrying_silver_scab') || Configsw.GetVarValue('weapons_carrying_swords_main', 'carrying_hide_silver_scabbard') )
			{
				thePlayer.GetInventory().GetAllItems(scabbards);	
				for(sw=0; sw<scabbards.Size(); sw+=1)
				{
					if ( thePlayer.GetInventory().GetItemCategory(scabbards[sw]) == 'silver_scabbards' )
					{
						if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'carrying_silver_scab') )
						{
							if ( !silverscabcopy && silvercopy )
							{
								silverscabcopy = (CEntity)theGame.CreateEntity( (CEntityTemplate)LoadResource(
								thePlayer.GetInventory().GetItemEntityUnsafe(scabbards[sw]).GetReadableName(),true ), thePlayer.GetWorldPosition()  );
								meshComponent = ( CMeshComponent ) silverscabcopy.GetComponentByClassName( 'CMeshComponent' );
								meshComponent.SetScale( Vector( 1.03, 1.03, 1 ) );
								silverscabcopy.AddTag('silver_scab_on_roach_invmod');
							}
						}
						
						if ( Configsw.GetVarValue('weapons_carrying_swords_main', 'carrying_hide_silver_scabbard') )
						{
							if ( !scabsilvercomp )
							{
								scabsilvercomp = (CDrawableComponent)((thePlayer.GetInventory().GetItemEntityUnsafe(scabbards[sw])).GetMeshComponent());
							}
						}
					}
				}
			}
			
			if ( !Configsw.GetVarValue('weapons_carrying_swords_main', 'carrying_silver_scab') )
			{
				if ( silverscabcopy )
				{
					silverscabcopy.Destroy(); 
				}
			}
			
		}
		else
		{
			if ( silverscabcopy )
			{
				silverscabcopy.Destroy(); 
			}
			if ( scabsilvercomp )
			{
				scabsilvercomp = NULL; 
			}
		}
	}
	
	
	function draw_with_anim( sword : name )
	{
		var pos : Vector;
		
		pos = thePlayer.GetWorldPosition();
		pos.Z -= 1;
		
		if ( sword == 'steel' )
		{
			steelcopy.BreakAttachment();
			steelcopy.Teleport( pos );

			AddTimer('teleport_steel',0.01);
		}
		else
		{
			silvercopy.BreakAttachment();
			silvercopy.Teleport( pos );
			
			AddTimer('teleport_silver',0.01);
		}
	}
	
	timer function teleport_steel( deltaTime : float , optional id : int)
	{
		steelcopycomp.SetVisible(false); 
		cant_hide_steel = false;
		AddTimer('teleport_steel2', 0.01);
	}
	timer function teleport_steel2( deltaTime : float , optional id : int)
	{
		//steelcopy.CreateAttachment( thePlayer, 'r_weapon' );
		Configsw.SetVarValue( 'weapons_carrying_swords_main', 		'carrying_enable_changes_swords',			"true" 	);
	}
	
	timer function teleport_silver( deltaTime : float , optional id : int)
	{
		silvercopycomp.SetVisible(false); 
		cant_hide_silver = false;
		AddTimer('teleport_silver2', 0.01);
	}
	timer function teleport_silver2( deltaTime : float , optional id : int)
	{
		//silvercopy.CreateAttachment( thePlayer, 'r_weapon' );
		Configsw.SetVarValue( 'weapons_carrying_swords_main', 		'carrying_enable_changes_swords',			"true" 	);
	}
	
	function sheathe_with_anim( sword : name )
	{
		if ( sword == 'steel' )
		{
			steelcopy.BreakAttachment();
			steelcopy.CreateAttachment( thePlayer, 'r_weapon' );
			cant_hide_steel = true;
			steelcopycomp.SetVisible(true); 
		}
		else
		{
			silvercopy.BreakAttachment();
			silvercopy.CreateAttachment( thePlayer, 'r_weapon' );
			cant_hide_silver = true;
			silvercopycomp.SetVisible(true); 
		}
	}
	function sheathe_with_anim_end( sword : name )
	{
		if ( sword == 'steel' )
		{
			steelcopy.BreakAttachment();
			cant_hide_steel = false;
		}
		else
		{
			silvercopy.BreakAttachment();
			cant_hide_silver = false;
		}
		Configsw.SetVarValue( 'weapons_carrying_swords_main', 		'carrying_enable_changes_swords',			"true" 	);
	}
	
	function Roach_hack_carrying( value : bool )
	{
		if ( value )
		{
			thePlayer.SetBehaviorVariable( 'isHoldingWeaponR', 1.f, true );
			thePlayer.SetBehaviorVariable( 'swordAdditiveBlendWeight', 1.f );
		}
		else
		{
			cant_hide_steel = false;
			cant_hide_silver = false;
			steelcopy.BreakAttachment();
			silvercopy.BreakAttachment();
			Configsw.SetVarValue( 'weapons_carrying_swords_main', 		'carrying_enable_changes_swords',			"true" 	);
		}
	}
}
	
function wcarrymod() : bool
{
	if ( theGame.GetInGameConfigWrapper().GetVarValue('weapons_carrying', 'disable_weapcarry_mod') || GetInvisibleEnt().CheckCutsceneAndSwordTrig() )
	{
		return false;
	}
	return true;
}