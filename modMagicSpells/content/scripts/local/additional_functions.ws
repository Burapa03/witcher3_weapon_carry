function EffectTypeToName_magicspells(effectType : EEffectType) : name
{
	switch(effectType)
	{
		case EET_SpellsSlowDownAverage :				return 'SpellsSlowDownAverage';	
		case EET_BlackfireShield :						return 'BlackfireShield';	
		case EET_Wintershield :							return 'Wintershield';	
		case EET_SpellsSlowDownCritical :				return 'SpellsSlowDownCritical';	
		case EET_Invisibilityspell :					return 'Invisibilityspell';	
		case EET_Energyshield :							return 'Energyshield';	
		case EET_QuilegShield :							return 'QuilegShield';	
		case EET_Rootstrain :							return 'Rootstrain';	
		case EET_LukatielSword :						return 'LukatielSword';	
		case EET_Abysswatcher :							return 'Abysswatcher';	
		case EET_BloodLeash :							return 'BloodLeash';	
		case EET_AssassinBless :						return 'AssassinBless';	
		case EET_CurseOfAssassin :						return 'CurseOfAssassin';	
		case EET_EyeOfTheStorm :						return 'EyeOfTheStorm';	
		case EET_CarrySpell :							return 'CarrySpell';	
		case EET_SeekerSpell :							return 'SeekerSpell';	
		
		default : 
			LogAssert(false, "EffectTypeToName: Effect type <<" + effectType + ">> is undefined!");
			return 'Nothing';
	}
}

function HACK_NO_MEMORY_TO_COMPILE_EffectNameToType_magicspells(effectName : name, out type : EEffectType, out abilityName : name) : bool
{
	var effectType, abilityNameStr : string;
	var found : bool;
	
	found = true;

	if(StrSplitFirst(NameToString(effectName),"_",effectType,abilityNameStr))
	{
		abilityName = effectName;	
	}
	else
	{
		effectType = effectName;	
		abilityName = '';
	}
	
	switch(effectType)
	{
		case "SpellsSlowDownAverage" :						type = EET_SpellsSlowDownAverage;		break;
		case "BlackfireShield" :							type = EET_BlackfireShield;				break;
		case "Wintershield" :								type = EET_Wintershield;				break;
		case "SpellsSlowDownCritical":						type = EET_SpellsSlowDownCritical;		break;
		case "Invisibilityspell":							type = EET_Invisibilityspell;			break;
		case "Energyshield":								type = EET_Energyshield;				break;
		case "QuilegShield":								type = EET_QuilegShield;				break;
		case "Rootstrain":									type = EET_Rootstrain;					break;
		case "LukatielSword":								type = EET_LukatielSword;				break;
		case "Abysswatcher":								type = EET_Abysswatcher;				break;
		case "BloodLeash":									type = EET_BloodLeash;					break;
		case "AssassinBless":								type = EET_AssassinBless;				break;
		case "CurseOfAssassin":								type = EET_CurseOfAssassin;				break;
		case "EyeOfTheStorm":								type = EET_EyeOfTheStorm;				break;
		case "CarrySpell":									type = EET_CarrySpell;					break;
		case "SeekerSpell":									type = EET_SeekerSpell;					break;
		
		default :
			found = false;
			break;
	}
	
	return found;
}


function spells_has_crossbow_equipped( out name__ : string ) : bool
{
	var xbow		: SItemUniqueId;
	var has			: bool;

	has = false;
	name__ = "";

	if ( thePlayer.GetInventory().GetItemEquippedOnSlot( EES_RangedWeapon,  xbow  ) )
	{
		has = true;
	}
	
	if ( has )
	{
		name__ = GetLocStringByKeyExt( thePlayer.GetInventory().GetItemLocalizedNameByUniqueID( xbow ) );
		return true;
	}
	else
	{
		return false;
	}
	
}

function is_holding_sword_spells( optional without_ardat : bool  ) : bool
{
	var currentWeapon : EPlayerWeapon;
	
	currentWeapon = thePlayer.GetCurrentMeleeWeaponType();
	
	if ( GetArdatBow() && !without_ardat )
	{
		return false;
	}
	
	if ( GetBloodForm().active && !GetArdatBow() )
	{
		return false;
	}
	
	if ( currentWeapon == PW_Steel || currentWeapon == PW_Silver )
	{
		return true;
	}
	
	
	return false;
}


function spells_can_dismember( actor : CActor, optional force : bool ) : bool
{
	if ( ( RandF() <= get_spells_dismember_chance() ) || force )
	{
		if ( !actor.HasTag( 'DisableDismemberment' ) && actor.IsOnGround()  )
		{
			if ( actor.IsHuman() || actor.IsAnimal() )
			{
				if ( theGame.GetInGameConfigWrapper().GetVarValue('magic_spells', 'spells_dismember_human') )
				{
					return true;
				}
			}
			else
			{
				if ( theGame.GetInGameConfigWrapper().GetVarValue('magic_spells', 'spells_dismember_monster') )
				{
					return true;
				}
			}
		}
	}
	
	return false;
}	


function find_position_spells( pos : Vector ) : Vector
{
	var tempPosition1, tempPosition2, outPosition,outNormal  : Vector;

	tempPosition1 = pos;
	tempPosition1.Z -= 10;
	
	tempPosition2 = pos;
	tempPosition2.Z += 10;

	if ( theGame.GetWorld().StaticTrace( tempPosition2, tempPosition1, outPosition, outNormal ) )
	{
		pos = outPosition;
	}
	return pos;
}


function register_cancel_input_spells()
{
	if ( !GetMagicDreamer().active )
	{
		theInput.RegisterListener( GetMagicVigil(),				'OnCbtDodgeSpells', 					'Dodge' );
		theInput.RegisterListener( GetMagicVigil(),				'OnCbtRollSpells',  					'CbtRoll' );
		theInput.RegisterListener( GetMagicVigil(),				'OnLockAndGuardSpells', 				'LockAndGuard' );
																										
		theInput.RegisterListener( GetMagicVigil(),				'OnCbtAttackLightSpells',  				'AttackLight' );
		theInput.RegisterListener( GetMagicVigil(),				'OnCbtAttackHeavySpells', 				'AttackHeavy' );
																										
		theInput.RegisterListener( GetMagicVigil(),				'OnCbtAttackLightSpells2',  			'AttackWithAlternateLight' );
		theInput.RegisterListener( GetMagicVigil(),				'OnCbtAttackHeavySpells2', 				'AttackWithAlternateHeavy' );
		
		GetMagicVigil().setCancelInputRegistered( true );
	}
}

function unregister_cancel_input_spells()
{
	if ( !GetMagicDreamer().active )
	{
		theInput.RegisterListener( thePlayer.GetInputHandler(), 'OnCbtDodge', 							'Dodge' );
		theInput.RegisterListener( thePlayer.GetInputHandler(), 'OnCbtRoll', 							'CbtRoll' );
		//theInput.RegisterListener( GetMagicVigil(),				'OnNewRollSpells', 						'CbtRoll' );
		theInput.RegisterListener( thePlayer.GetInputHandler(), 'OnCbtLockAndGuard', 					'LockAndGuard' );
					
		theInput.RegisterListener( thePlayer.GetInputHandler(), 'OnCbtAttackLight', 					'AttackLight' );
		theInput.RegisterListener( thePlayer.GetInputHandler(), 'OnCbtAttackHeavy', 					'AttackHeavy' );
		
		theInput.RegisterListener( thePlayer.GetInputHandler(), 'OnCbtAttackWithAlternateLight', 		'AttackWithAlternateLight' );
		theInput.RegisterListener( thePlayer.GetInputHandler(), 'OnCbtAttackWithAlternateHeavy', 		'AttackWithAlternateHeavy' );
		
		if ( GetArdatBow().ardat_bow_active )
		{
			GetArdatBow().Register_Ardat_Keys_MainState();
		}
		
		if ( GetMagicAddCombat().active )
		{
			GetMagicAddCombat().MCombatRegisterListeners();
		}
		if ( SPGetSpiritualBlade().active )
		{
			SPGetSpiritualBlade().registerInputs();
		}
		
		GetMagicVigil().setCancelInputRegistered( false );
	}
}

function clear_guarding_buffs_spells( keep_quen : bool )
{
	if ( !keep_quen )
	{	
		GetWitcherPlayer().FinishQuen( true, true );
	}
	thePlayer.RemoveBuff( EET_BlackfireShield );
	thePlayer.RemoveBuff( EET_Wintershield );
	thePlayer.RemoveBuff( EET_Energyshield );
	thePlayer.RemoveBuff( EET_QuilegShield );
}

function guarding_buffs_spells() : bool
{
	return 	thePlayer.HasBuff( EET_BlackfireShield ) 
			|| thePlayer.HasBuff( EET_Wintershield )
			|| thePlayer.HasBuff( EET_Energyshield )      
			|| thePlayer.HasBuff( EET_QuilegShield )                                          
			;
}

function GetMagicEffectRight() : CEntity
{
	var right_effect 			 : CEntity;
	
	right_effect = (CEntity)theGame.GetEntityByTag( 'magic_spell_right_hand_fx' );
	return right_effect;
}

function GetMagicEffectLeft() : CEntity
{
	var left_effect 			 : CEntity;
	
	left_effect = (CEntity)theGame.GetEntityByTag( 'magic_spell_left_hand_fx' );
	return left_effect;
}

function Spells_drain_stamina( stamina_cost : float, stamina_delay : float, signskill : ESkill, optional force_delay : bool )
{
	stamina_cost = CalculateAttributeValue( GetWitcherPlayer().GetSkillAttributeValue( signskill, 'stamina_cost', false, true ) );
	stamina_cost += stamina_cost * get_stamina_cost_mult(); 
	
	if ( !force_delay )
	{
		stamina_delay = CalculateAttributeValue( GetWitcherPlayer().GetSkillAttributeValue( signskill, 'stamina_delay', false, true ) );
		stamina_delay += stamina_delay * get_stamina_delay_mult(); 
	}
		
	Spells_drain_stamina_final( stamina_cost, stamina_delay );
}

function Spells_drain_stamina_cut( div : float, stamina_cost : float, stamina_delay : float, signskill : ESkill )
{
	stamina_cost = CalculateAttributeValue( GetWitcherPlayer().GetSkillAttributeValue( signskill, 'stamina_cost', false, true ) );
	stamina_cost += stamina_cost * get_stamina_cost_mult(); 
	stamina_cost *= div; 
	
	stamina_delay = CalculateAttributeValue( GetWitcherPlayer().GetSkillAttributeValue( signskill, 'stamina_delay', false, true ) );
	stamina_delay += stamina_delay * get_stamina_delay_mult(); 
	stamina_delay *= div; 
		
	Spells_drain_stamina_final( stamina_cost, stamina_delay );
}

function Spells_drain_stamina_custom( stamina_cost : float, stamina_delay : float )
{
	//var stamina_cost : float;

	//stamina_cost = Spells_overall_stamina_cost();
	stamina_cost += stamina_cost * get_stamina_cost_mult(); 
	//stamina_cost *= reduction_mult;

	stamina_delay += stamina_delay * get_stamina_delay_mult(); 
		
	Spells_drain_stamina_final( stamina_cost, stamina_delay );
}

function Spells_overall_stamina_cost() : float
{
	var stamina_cost  : float;
	
	stamina_cost = CalculateAttributeValue( GetWitcherPlayer().GetSkillAttributeValue( S_Magic_1, 'stamina_cost', false, true ) );
	stamina_cost += CalculateAttributeValue( GetWitcherPlayer().GetSkillAttributeValue( S_Magic_2, 'stamina_cost', false, true ) );
	stamina_cost += CalculateAttributeValue( GetWitcherPlayer().GetSkillAttributeValue( S_Magic_3, 'stamina_cost', false, true ) );
	stamina_cost += CalculateAttributeValue( GetWitcherPlayer().GetSkillAttributeValue( S_Magic_4, 'stamina_cost', false, true ) );
	stamina_cost += CalculateAttributeValue( GetWitcherPlayer().GetSkillAttributeValue( S_Magic_5, 'stamina_cost', false, true ) );
	
	stamina_cost = stamina_cost / 5;
	
	return stamina_cost;
}

function can_interrupt_custom_spells() : bool
{
	var can : bool;
	
	can = false;

	if ( GetMagicVigil().is_in_custom_anim )
	{
		if ( GetMagicVigil().state_name == 'SwordRingSpells' )
		{
			if ( GetMagicVigil().can_interrupt )
			{
				can = true;
			}
			else if ( GetMagicVigil().spell_name != 'sword_aard_cone' )
			{
				can = true;
			}
		}
		else
		{
			if ( GetMagicVigil().can_interrupt )
			{
				can = true;
			}
		}
	}

	
	return can;
}

function spell_cast_allowed() : bool
{
	var entities_int						: array<CGameplayEntity>;
	var i 									: int;
	var cond_0, cond_1, cond_2 				: bool;
	var weapons 							: array< SItemUniqueId >;
	
	if ( GetMagicVigil().filling_custom_spell_book )
	{
		return true;
	}
	
	cond_0 = true;
	cond_1 = true;
	cond_2 = true;
	
	weapons = thePlayer.GetInventory().GetHeldWeapons();
	for( i=0; i<weapons.Size(); i+=1 )
	{	
		if ( thePlayer.GetInventory().IsItemCrossbow( weapons[i] ) 
			|| 	thePlayer.GetInventory().IsItemBolt( weapons[i] ) 
			|| 	thePlayer.GetInventory().IsItemBomb( weapons[i] ) )
		{	return false;	 }
	}
	
	if (  !GetMagicVigil().is_in_manual_aiming
		  //&& thePlayer.GetStatPercents( BCS_Stamina ) > 0.8
		  && !GetWitcherPlayer().IsCastingSign()
		  && thePlayer.GetBIsInputAllowed()
		  && thePlayer.GetBIsCombatActionAllowed()
		  && ( thePlayer.IsActionAllowed(EIAB_Signs) || GetMagicVigil().GetCurrentStateName() == 'Spell_New_Roll' )
		  && thePlayer.GetCurrentStateName() != 'Meditation' && thePlayer.GetCurrentStateName() != 'MeditationWaiting'
		  //&& thePlayer.GetCombatAction() == EBAT_EMPTY
		  //&&  thePlayer.GetCombatAction() != EBAT_LightAttack
		  //&& thePlayer.IsActionAllowed(EIAB_Dodge)
		  && ( thePlayer.GetCurrentStateName() == 'CombatFists' || thePlayer.GetCurrentStateName() == 'CombatSilver' 
				|| thePlayer.GetCurrentStateName() == 'Exploration' || thePlayer.GetCurrentStateName() == 'CombatSteel' )
		  && thePlayer.rangedWeapon.GetCurrentStateName() != 'State_WeaponHolster'
		  && !GetArdatBow().lock_input
		  
		  && !GetMagicVigil().ulacileTransfer

			/*
			&& thePlayer.GetCurrentStateName() != 'AimThrow'
			&& thePlayer.GetCurrentStateName() != 'Unconscious'
			&& thePlayer.GetCurrentStateName() != 'Sailing'
			&& thePlayer.GetCurrentStateName() != 'Sailing'
			*/
	   )
	{
		cond_0 = true;
	}
	else
	{
		cond_0 = false;
	}
		
		
	
	if ( theGame.GetInteractionsManager().GetActiveInteraction() || thePlayer.IsInsideInteraction() )
	{
		cond_2 = false;
	}
	
	if ( FactsQuerySum( "spells_interaction_progress" ) >0 )
	{
		cond_1 = false;
	}
	
	return ( cond_0 && cond_1 && cond_2 );

}

function check_bolts_spells( optional holding : bool ) : Bool
{
	var idit 			: SItemUniqueId;
	var value, value2	: bool;
	var itemName		: name;
	
	value = false;
	
	GetWitcherPlayer().GetItemEquippedOnSlot(EES_Bolt, idit);
	
	itemName = thePlayer.GetInventory().GetItemName( idit );
	
	if ( thePlayer.GetInventory().IsItemCrossbow( thePlayer.GetInventory().GetItemFromSlot('l_weapon') ) )
	{
		value = true;
	}
	else
	{
		value = false;
	}
	
	if ( itemName != 'Split Bolt' && itemName != 'Split Bolt Legendary' )
	{
		value = true;
	}
	else
	{
		value = false;
	}
	
	if ( theGame.GetInGameConfigWrapper().GetVarValue('magic_spells_main', 'use_only_simple_bolts_for_xbow_spells') )
	{
		if ( itemName == 'Bodkin Bolt' || itemName == 'Harpoon Bolt' )
		{
			value = true;
		}
		else
		{
			value = false;
		}
	}
	
	if ( holding )
	{
		if ( thePlayer.rangedWeapon.GetCurrentStateName() != 'State_WeaponWait' )
		{
			value2 = true;
		}
		else
		{
			value2 = false;
		}
		
		value = value && value2;
	}
	
	return value;
}

function get_spellpower_spells( total : bool, optional signskill : ESkill ) : Float
{
	var sp 												: SAbilityAttributeValue;
	var valueAbility 									: float;
	
	if ( total )
	{
		sp = GetWitcherPlayer().GetTotalSignSpellPower (S_Magic_1);
		sp += GetWitcherPlayer().GetTotalSignSpellPower(S_Magic_2);
		sp += GetWitcherPlayer().GetTotalSignSpellPower(S_Magic_3);
		sp += GetWitcherPlayer().GetTotalSignSpellPower(S_Magic_4);
		sp += GetWitcherPlayer().GetTotalSignSpellPower(S_Magic_5);
		
		valueAbility = sp.valueMultiplicative / 5 - 1;
	}
	else
	{
		sp = GetWitcherPlayer().GetTotalSignSpellPower(signskill);
		
		valueAbility = sp.valueMultiplicative - 1;
	}
	
	//theGame.witcherLog.AddMessage("valueAbility = " + valueAbility );
	
	//theGame.witcherLog.AddMessage("sign skill = " + (string)( GetMagicVigil().get_signskill_spells() ) );
	
	return valueAbility;
}

function get_spellpower_spells_signs() : Float
{
	var sp 												: SAbilityAttributeValue;
	var valueAbility 									: float;
	
	switch( GetWitcherPlayer().GetEquippedSign() )
	{
		case ST_Aard:
			{
				sp = GetWitcherPlayer().GetTotalSignSpellPower (S_Magic_1);
			}
			break;
		case ST_Axii:
			{
				sp = GetWitcherPlayer().GetTotalSignSpellPower (S_Magic_5);
			}
			break;
		case ST_Igni:
			{
				sp = GetWitcherPlayer().GetTotalSignSpellPower (S_Magic_2);
			}
			break;
		case ST_Yrden:
			{
				sp = GetWitcherPlayer().GetTotalSignSpellPower (S_Magic_3);
			}
			break;
		case ST_Quen:
			{
				sp = GetWitcherPlayer().GetTotalSignSpellPower (S_Magic_4);
			}
			break;
		default:		
			break;
	}
	valueAbility = sp.valueMultiplicative - 1;
	
	return valueAbility;
}

function GetMagicShootSpells() : CEntity
{
	var hand 			 : CEntity;
	
	hand = theGame.GetEntityByTag( 'magic_spell_shoot_effect' );
	return hand;
}

function GetMagicAimSpells() : CEntity
{
	var hand 			 : CEntity;
	
	hand = theGame.GetEntityByTag( 'magic_spell_aim_effect' );
	return hand;
}

function GetMagicVigil() : W3MagicVigil
{
	var vigil 			 : W3MagicVigil;
	
	vigil = (W3MagicVigil)theGame.GetEntityByTag( 'W3MagicVigil' );
	return vigil;
}

function GetMagicDreamer() : W3MagicDreamer
{
	var dreamer 			 : W3MagicDreamer;
	
	dreamer = (W3MagicDreamer)theGame.GetEntityByTag( 'W3MagicDreamer' );
	return dreamer;
}

function get_magic_item_quickslot() : name
{
	var i 					: int;
	var item_name 			: name;
	var item_names 			: array<name>;
	
	item_names = GetMagicVigil().get_quickslot_item_names();

	item_name = 'empty';

	for( i=0; i<item_names.Size(); i+=1 )
	{
		if( GetWitcherPlayer().IsItemEquippedByName( item_names[i] ) && GetWitcherPlayer().GetInventory().GetItemId( item_names[i] ) == GetWitcherPlayer().GetSelectedItemId() )
		{		
			item_name = item_names[i];		
		}
	}

	return item_name;
}

function get_magic_item_trophy() : name
{
	var i 					: int;
	var item_name 			: name;
	var item_names 			: array<name>;
	
	item_names = GetMagicVigil().get_trophy_item_names();

	item_name = 'empty';

	for( i=0; i<item_names.Size(); i+=1 )
	{
		if( GetWitcherPlayer().GetHorseManager().IsItemEquippedByName( item_names[i] ) )
		{		
			item_name = item_names[i];		
		}
	}

	return item_name;
}

function spells_get_pelvis_name(	actor: CActor	) : name
{
	var boneName : name;
	var boneIndex : int;
	
	boneName = 'pelvis';
	boneIndex = actor.GetBoneIndex( boneName );		
	if( boneIndex == -1 )
	{
		boneName = 'k_pelvis_g';
	}
	
	return boneName;
}

function spells_has_enough_stamina( signskill : ESkill ) : bool
{
	var stamina_cost : float;

	stamina_cost = CalculateAttributeValue( GetWitcherPlayer().GetSkillAttributeValue( signskill, 'stamina_cost', false, true ) );
	stamina_cost += stamina_cost * get_stamina_cost_mult(); 
	
	return spells_has_enough_stamina_final( stamina_cost );
}

function spells_has_enough_stamina_sword( signskill : ESkill ) : bool
{
	var stamina_cost : float;

	stamina_cost = CalculateAttributeValue( GetWitcherPlayer().GetSkillAttributeValue( signskill, 'stamina_cost', false, true ) );
	stamina_cost += stamina_cost * get_stamina_cost_mult(); 
	stamina_cost *= 0.5;
	
	return spells_has_enough_stamina_final( stamina_cost );
}

function spells_has_enough_stamina_custom( stamina_cost : float, optional signskill : ESkill ) : bool
{
	//var stamina_cost : float;

	//stamina_cost = Spells_overall_stamina_cost();
	stamina_cost += stamina_cost * get_stamina_cost_mult(); 
	//stamina_cost *= reduction_mult;

	return spells_has_enough_stamina_final( stamina_cost );
}

function can_init_swordless_spells() : Bool
{
	/*
	if ( 	thePlayer.GetCurrentStateName() == 'CombatFists' 
			//&& thePlayer.IsInCombat()
			&& !GetWitcherPlayer().IsInFistFight() 
			&& !thePlayer.IsInFistFightMiniGame() 
			&& ( thePlayer.GetInventory().HasItem('spelltome_doll') || GetWitcherPlayer().GetHorseManager().IsItemEquippedByName('spelltome_doll') )
		)
		*/
		
		
	if ( 	
			//!is_holding_sword_spells()
			thePlayer.GetCurrentStateName() == 'CombatFists' 
			&& thePlayer.IsInCombat()
			&& !Spells_IsInFistFight() 
			&& !GetBloodForm().active
			//&& ( thePlayer.GetInventory().HasItem('spelltome_doll') || GetWitcherPlayer().GetHorseManager().IsItemEquippedByName('spelltome_doll') )
			&& ( GetWitcherPlayer().GetHorseManager().IsItemEquippedByName('spelltome_doll') )
		)
	{ 
		return true; 
	}
	else
	{ 
		return false;
	}
}


function register_swordless_input_spells()
{
	theInput.RegisterListener( GetMagicDreamer(),			'OnSwordless_Dodge', 					'Dodge' );
	theInput.RegisterListener( GetMagicDreamer(),			'OnSwordless_Roll',  					'CbtRoll' );
	theInput.RegisterListener( GetMagicDreamer(),			'OnSwordless_Guard', 					'LockAndGuard' );
																									
	theInput.RegisterListener( GetMagicDreamer(),			'OnSwordless_AttackLight',  			'AttackLight' );
	theInput.RegisterListener( GetMagicDreamer(),			'OnSwordless_AttackHeavy', 				'AttackHeavy' );
																									
	theInput.RegisterListener( GetMagicDreamer(),			'OnSwordless_AttackLight2',  			'AttackWithAlternateLight' );
	theInput.RegisterListener( GetMagicDreamer(),			'OnSwordless_AttackHeavy2', 			'AttackWithAlternateHeavy' );
	
	theInput.RegisterListener( GetMagicDreamer(), 			'OnSwordless_AttackLightSpecial', 		'SpecialAttackLight' );
	theInput.RegisterListener( GetMagicDreamer(),			'OnSwordless_AttackHeavySpecial', 		'SpecialAttackHeavy' );
	theInput.RegisterListener( GetMagicDreamer(),			'OnSwordless_AttackLightSpecialAlt', 	'SpecialAttackWithAlternateLight' );
	theInput.RegisterListener( GetMagicDreamer(),			'OnSwordless_AttackHeavySpecialAlt', 	'SpecialAttackWithAlternateHeavy' );
}

function unregister_swordless_input_spells()
{
	theInput.RegisterListener( thePlayer.GetInputHandler(), 'OnCbtDodge', 							'Dodge' );
	theInput.RegisterListener( thePlayer.GetInputHandler(), 'OnCbtRoll', 							'CbtRoll' );
	//theInput.RegisterListener( GetMagicVigil(),				'OnNewRollSpells', 						'CbtRoll' );
	theInput.RegisterListener( thePlayer.GetInputHandler(), 'OnCbtLockAndGuard', 					'LockAndGuard' );
				
	theInput.RegisterListener( thePlayer.GetInputHandler(), 'OnCbtAttackLight', 					'AttackLight' );
	theInput.RegisterListener( thePlayer.GetInputHandler(), 'OnCbtAttackHeavy', 					'AttackHeavy' );
	
	theInput.RegisterListener( thePlayer.GetInputHandler(), 'OnCbtAttackWithAlternateLight', 		'AttackWithAlternateLight' );
	theInput.RegisterListener( thePlayer.GetInputHandler(), 'OnCbtAttackWithAlternateHeavy', 		'AttackWithAlternateHeavy' );
	
	theInput.RegisterListener( thePlayer.GetInputHandler(), 'OnCbtSpecialAttackLight', 				'SpecialAttackLight' );
	theInput.RegisterListener( thePlayer.GetInputHandler(), 'OnCbtSpecialAttackHeavy', 				'SpecialAttackHeavy' );
	theInput.RegisterListener( thePlayer.GetInputHandler(), 'OnCbtSpecialAttackWithAlternateLight', 'SpecialAttackWithAlternateLight' );
	theInput.RegisterListener( thePlayer.GetInputHandler(), 'OnCbtSpecialAttackWithAlternateHeavy', 'SpecialAttackWithAlternateHeavy' );
}

function spell_manual_aiming_allowed() : bool
{
	if (
		  thePlayer.GetStatPercents( BCS_Stamina ) > 0.19
		  && !GetWitcherPlayer().IsCastingSign()
		  && thePlayer.GetBIsInputAllowed()
		  && thePlayer.IsActionAllowed(EIAB_Signs)
		  && !thePlayer.IsHoldingItemInLHand()
		  && !thePlayer.GetInventory().IsItemCrossbow(thePlayer.GetSelectedItemId()) 
		  && !thePlayer.GetInventory().IsItemBomb(thePlayer.GetSelectedItemId()) 
		  //&& !thePlayer.GetInventory().IsItemUsable(thePlayer.GetSelectedItemId())
		  && thePlayer.GetCurrentStateName() != 'Meditation' && thePlayer.GetCurrentStateName() != 'MeditationWaiting'
		)
	{
		return true;
	}
	else
	{
		return false;
	}
}

function disable_run_spells() : bool
{
	if ( thePlayer.GetCurrentStateName() == 'camera_ardat_state' )
	{
		return true;
	}
	else
	{
		return false;
	}
}
function disable_sprint_spells() : bool
{
	if ( thePlayer.GetCurrentStateName() == 'camera_ardat_state' )
	{
		return true;
	}
	else
	{
		return false;
	}
}

function TestLineOfSight_spells( pos : Vector ) : bool
{
	var traceStartPos, traceEndPos, traceEffect, normal : Vector;
	
	traceStartPos = thePlayer.GetWorldPosition();
	traceEndPos = pos;
	
	traceStartPos.Z += 1.8;
	traceEndPos.Z += 1.8;
	
	if( theGame.GetWorld().StaticTrace( traceStartPos, traceEndPos, traceEffect, normal ) )
	{
		if( traceEndPos == traceEffect )
		{
			return true;
		}
		return false;
	}
	else
	{
		return true;
	}
}

function spell_check_crange() : bool
{
	if ( 	
		GetAssassinChain() 
		//&& thePlayer.GetCombatAction() != EBAT_SpecialAttack_Light 
		&& thePlayer.GetCombatAction() != EBAT_SpecialAttack_Heavy 
		&& !GetMagicVigil().is_inside_energy 
		&& !GetMagicVigil().is_inside_veil
		&& is_holding_sword_spells()
		&& thePlayer.GetCurrentStateName() != 'CombatFists'
		&& !thePlayer.HasBuff( EET_LukatielSword )
		&& GetMagicVigil().spell_name != 'death_harbinger'
		&& GetMagicVigil().spell_name != 'ardent'
		)
	{
		return true;
	}
	
	if ( 	
		GetMagicAddCombat().active && ( !GetSummonedShield().active || GetSummonedShield().shieldAttack || GetMagicAddCombat().animType == ATS_ShieldAttack )
		&& !thePlayer.IsPerformingFinisher()
		//&& thePlayer.GetCombatAction() != EBAT_SpecialAttack_Light 
		//&& thePlayer.GetCombatAction() != EBAT_SpecialAttack_Heavy 
		//&& !GetMagicVigil().is_inside_energy 
		//&& !GetMagicVigil().is_inside_veil
		&& is_holding_sword_spells()
		&& thePlayer.GetCurrentStateName() != 'CombatFists'
		//&& !thePlayer.HasBuff( EET_LukatielSword )
		&& GetMagicVigil().spell_name != 'death_harbinger'
		&& GetMagicVigil().spell_name != 'ardent'
		)
	{
		return true;
	}
	
	/*
	if ( SPGetSpiritualBlade().active && SPGetSpiritualBlade().fastSlashes )
	{
		return true;
	}
	*/
	if ( SPGetSpiritualBlade().active && SPGetSpiritualBlade().specialCharge )
	{
		return true;
	}
	
	
	//if (  ) 
	
	return false;
}

function spells_custom_attack_range( data : CPreAttackEventData ) : array< CGameplayEntity >
{
	var i							: int;
	var targets0, targets1 		: array<CGameplayEntity>;
	var ent, ent2					: CEntity;
	var distance, angle			: float;
	var slotMatrix					: Matrix;
	var position 					: Vector;
	var mod						: float;
	var posPL, posAct				: Vector;
	var firstFastSlash			: bool;
	
	targets0.Clear();
	targets1.Clear();
	
	if ( SPGetSpiritualBlade().active && SPGetSpiritualBlade().fastSlashes )
	{
		firstFastSlash = false;
	
		if ( SPGetSpiritualBlade().fastSlashesStarted )
		{
			//theGame.witcherLog.AddMessage("first slash"  );
			
			FindGameplayEntitiesInCone( targets1, thePlayer.GetWorldPosition(), VecHeading( thePlayer.GetHeadingVector() ), 10, 1.9, 999 );
			firstFastSlash = true;
		}
		else
		{
			FindGameplayEntitiesInCone( targets1, thePlayer.GetWorldPosition(), VecHeading( thePlayer.GetHeadingVector() ), 210, 1.9, 999 );
		}
			
		posPL = thePlayer.GetWorldPosition();
		posPL.Z += 0.8;
		for( i=targets1.Size()-1; i>=0; i-=1) //for( i=0; i<targets1.Size(); i+=1 )
		{	
			posAct = targets1[i].GetWorldPosition();
			if ( AbsF( posAct.Z - posPL.Z ) > 2.5 )
			{
				targets1.EraseFast( i );
			}
			if ( !spells_checkAttitude( (CActor)targets1[i] ) )
			{
				targets1.EraseFast( i );
			}
		}
		for( i=0; i<targets1.Size(); i+=1 )
		{
			if ( firstFastSlash )
			{
				targets1[i].AddTag('firstFastSlashTarget');
			}
		}
		
		return targets1;
	}
	
	if ( SPGetSpiritualBlade().active && SPGetSpiritualBlade().specialCharge )
	{
		thePlayer.GatherEntitiesInAttackRange( targets0, 'runeword2_light' );
		
		return targets0;
	}
	
	if ( GetMagicAddCombat().active && !thePlayer.IsPerformingFinisher() && GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Blades' )
	{
		if ( thePlayer.IsDoingSpecialAttack( true ) )
		{
			distance = 3.5;
			angle =	30;
			
			//theGame.witcherLog.AddMessage("<font size=\"40\">" + "SPECIAL HEAVY" + "</font>"  );
		}
		else 
		if ( thePlayer.IsDoingSpecialAttack( false ) )
		{
			distance = 2.5;
			angle =	360;
			
		}
		else
		if ( GetMagicAddCombat().animType == ATS_SweepBlades || GetMagicAddCombat().animType == ATS_ChargedAttackBlades )
		{
			distance = 2.5;
			angle =	360;
			
		}
		else
		if ( GetMagicAddCombat().animType == ATS_ComboBlades )
		{
			distance = 2.5;
			angle =	360;
			
		}
		
		else
		{
			distance = 2;
			angle =	GetMagicAddCombat().bladesAttAngles;
			
			/*
			0 - 	40
			1 - 	40
			2 - 	40
			3 - 	40
			4 - 	150
			5 - 	40
			6 - 	150
			7 - 	150
			8 - 	40
			9 - 	150
			10 - 	40
			11 - 	40
			12 - 	360
			13 - 	360
			14 - 	360
			15 - 	40
			16 - 	180
			17 - 	40
			18 - 	120
			19 - 	40
			20 - 	40
			21 - 	360
			22 - 	40
			23 - 	40
			24 - 	40
			25 - 	40
			26 - 
			27 -
			28 - 	90
			*/
			
			
		}
		
		
		FindGameplayEntitiesInCone( targets1, thePlayer.GetWorldPosition(), VecHeading( thePlayer.GetWorldForward() ), angle, distance, 999 );
		posPL = thePlayer.GetWorldPosition();
		posPL.Z += 0.8;
		for( i=targets1.Size()-1; i>=0; i-=1) //for( i=0; i<targets1.Size(); i+=1 )
		{	
			posAct = targets1[i].GetWorldPosition();
			if ( AbsF( posAct.Z - posPL.Z ) > 2.5 )
			{
				targets1.EraseFast( i );
			}
		}
		
		return targets1;
	}
	
	if ( GetMagicAddCombat().active && !thePlayer.IsPerformingFinisher() && GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Spear' )
	{
		if ( GetMagicAddCombat().vanillaLspecial )
		{
			angle =	360;
			//theGame.witcherLog.AddMessage("<font size=\"40\">" + "SPECIAL LIGHT = " + "</font>"  );
			mod = 0.2;
		}
		else 
		if ( GetMagicAddCombat().vanillaHspecial )
		{
			angle =	30;
			//theGame.witcherLog.AddMessage("<font size=\"40\">" + "SPECIAL HEAVY = " + "</font>"  );
			mod = 0.2;
		}
		else
		{
			angle =	GetMagicAddCombat().curAttAngle;
			if ( GetMagicAddCombat().animType == ATS_Far || GetMagicAddCombat().animType == ATS_Thrust )
			{
				mod = 0.2;
			}
			else
			{
				mod = -0.5;
			}
			
			if ( GetSummonedShield().shieldAttack )
			{
				mod = 0.2;
				angle = 40;
			}
			
			if ( GetMagicAddCombat().animType == ATS_ShieldAttack )
			{
				mod = 0.2;
				angle = 360;
			}
			
			if ( GetMagicAddCombat().animType == ATS_Combo )
			{
				mod = 0;
			}
		}
	
		targets1.Clear();
	
		GetMagicAddCombat().theta_weapon.CalcEntitySlotMatrix('weapon_tip', slotMatrix);
		position = MatrixGetTranslation( slotMatrix );
		
		
		distance = VecDistance2D( thePlayer.GetWorldPosition(), position ) + mod;
		
		if ( GetMagicAddCombat().animType == ATS_Combo )
		{
			distance = 2;
		}
		
		FindGameplayEntitiesInCone( targets1, thePlayer.GetWorldPosition(), VecHeading( thePlayer.GetWorldForward() ), angle, distance, 999 );
		
		return targets1;
	}
	
	thePlayer.GatherEntitiesInAttackRange( targets0, 'slash_short' );
	
	if ( thePlayer.GetCombatAction() == EBAT_SpecialAttack_Light  )
	{
		targets0.Clear();
		thePlayer.GatherEntitiesInAttackRange( targets0, 'specialattacklight' );
		FindGameplayEntitiesInCone( targets1, thePlayer.GetWorldPosition(), VecHeading( thePlayer.GetWorldForward() ), 360, 4, 999 );
	}
	else
	if ( data.swingDir == 0 || data.swingDir == 1 || data.swingType == 4 )
	{
		thePlayer.GatherEntitiesInAttackRange( targets1, 'runeword2_heavy' );
	}
	else
	{
		FindGameplayEntitiesInCone( targets1, thePlayer.GetWorldPosition(), VecHeading( thePlayer.GetWorldForward() ), 150, 4, 999 );
	}
	
	for( i=0; i<targets0.Size(); i+=1 )
	{	
		if ( !targets1.Contains( targets0[i] ) )
		{
			targets1.PushBack( targets0[i] );
			//theGame.witcherLog.AddMessage("PUSHBACK " );
		}
	}
	
	
	return targets1;
}

function check_for_casual_npc_spells( npc : CNewNPC ) : bool
{
	if( !npc.HasAbility( 'SkillBoss' ) 
		&& !npc.HasAbility( 'Boss' ) 
		&& !npc.HasAbility( 'InstantKillImmune' )  
		&& !npc.HasTag( 'olgierd_gpl' ) 
		&& !npc.WillBeUnconscious() 
		&& !npc.IsVIP()
		)
	{
		return true;
	}
	
	return false;
}

function check_for_disarming_spells( bone : name, npc : CNewNPC ) : bool
{

	//if ( RandF() < 0.3 )
	//{
		if( npc.IsHuman() 
			&& !npc.HasAbility( 'SkillBoss' ) 
			&& !npc.HasAbility( 'Boss' ) 
			&& !npc.HasAbility( 'InstantKillImmune' )  
			&& !npc.HasTag( 'olgierd_gpl' ) 
			&& !npc.WillBeUnconscious() 
			&& !npc.IsVIP()
			)
		{
			switch( bone )
			{
				case 'r_bicep' :				return true;	
				case 'r_bicep2' :				return true;
				case 'r_forearm' :				return true;
				case 'r_forearmRoll1' :			return true;	
				case 'r_forearmRoll2' :			return true;
				case 'r_hand' :					return true;
				case 'r_handRoll' :				return true;
				case 'r_weapon' :				return true;	
				case 'r_elbowRoll' :			return true;
				case 'r_shoulder' :				return true;
				case 'r_shoulderRoll' :			return true;	
				default : 						return false;
			}
		}
		else
		{
			return false;
		}
	//}
}


function check_for_disarming2_spells( ind : int, actor : CActor ) : bool
{
	var boneName : name;

	boneName = ((CMovingPhysicalAgentComponent)actor.GetMovingAgentComponent()).GetRagdollBoneName( ind );
	
	if ( check_for_disarming_spells( boneName, ((CNewNPC) actor) ) )
	{
		return true;
	}
	
	return false;
}

function check_for_restraining_spells( actor : CActor ) : bool
{
	var monsterCategory 			: EMonsterCategory;
	var tmpName 					: name;
	var tmpBool 					: bool;
	
	theGame.GetMonsterParamsForActor( actor, monsterCategory, tmpName, tmpBool, tmpBool, tmpBool);

	return 	actor.IsOnGround()
			&&	monsterCategory != MC_Specter
			&& 	check_for_casual_npc_spells( ((CNewNPC)actor) )
	;
}


function spells_enable_scout_hos_mark( val : bool ) 
{
	var i       		: int;
	var items   		: array<SItemUniqueId>;
	var head    		: CEntity;
	
	if ( val )
	{
		GetWitcherPlayer().AddTimer('HoSBurningMark', 0.5f, true);
	}
	else
	{
		GetWitcherPlayer().RemoveTimer('HoSBurningMark');
		
		items = thePlayer.inv.GetItemsByCategory('head');
		for(i=0; i<items.Size(); i+=1)
		{
			head = thePlayer.inv.GetItemEntityUnsafe(items[i]);
			head.DestroyEffect('geralt_face_mark_branding');
		}
	}
}

function spells_set_time_scale( set : bool, src : name, optional slow : float, optional prio : int ) 
{
	if ( set )
	{
		theGame.SetTimeScale( slow, src, prio, false, true );
	}
	else
	{
		theGame.RemoveTimeScale( src );
	}
}

function has_stam_for_stream_spells() : bool
{
	return spells_has_enough_stamina_final( 1 );
}

function Spells_drain_stamina_stream( stamina_cost : float, stamina_delay : float, delta : float )
{
	var real_cost : float;
	
	real_cost = stamina_cost * delta;

	Spells_drain_stamina_final( real_cost, stamina_delay );
}

function spells_has_enough_stamina_final( stamina_cost : float ) : bool
{
	var has : bool;
	
	has = false;
	GetMagicVigil().set_adrenaline_cast_spells( false );

	if ( !theGame.GetInGameConfigWrapper().GetVarValue('magic_spells_main', 'sp_rage_adr_disable') )
	{
		if ( sp_rage_adr_prioriy() )
		{
			if( thePlayer.CanUseSkill( S_Perk_09 ) && thePlayer.GetStat(BCS_Focus) >= stamina_cost/100 )
			{
				has = true;
				GetMagicVigil().set_adrenaline_cast_spells( true );
			}
			else
			if ( thePlayer.GetStat(BCS_Stamina) >= stamina_cost )
			{
				has = true;
			}
		}
		else
		{
			if ( thePlayer.GetStat(BCS_Stamina) >= stamina_cost )
			{
				has = true;
			}
			else
			if( thePlayer.CanUseSkill( S_Perk_09 ) && thePlayer.GetStat(BCS_Focus) >= stamina_cost/100 )
			{
				has = true;
				GetMagicVigil().set_adrenaline_cast_spells( true );
			}
		}
	}
	else
	{
		if ( thePlayer.GetStat(BCS_Stamina) >= stamina_cost )
		{
			has = true;
		}
	}
	
	if ( !has )
	{
		thePlayer.SetShowToLowStaminaIndication( stamina_cost );
	}
	
	return has;
}

function Spells_drain_stamina_final( stamina_cost : float, stamina_delay : float )
{
	if ( GetMagicVigil().use_adrenaline_cast )
	{
		thePlayer.DrainFocus( stamina_cost/100 );
	}
	else
	{
		GetWitcherPlayer().DrainStamina( ESAT_FixedValue, stamina_cost, stamina_delay ); 
	}
}

function spells_em_bolt_cr()
{
	var bolt 	: W3BoltProjectile;
	
	if ( !theGame.GetEntityByTag( 'spells_em_bolt' ) )
	{
		bolt = (W3BoltProjectile)theGame.CreateEntity((CEntityTemplate)LoadResource("items\weapons\projectiles\witcher_bolts\tracking_bolt.w2ent",true), Vector(0,0,0) );
		bolt.AddTag('spells_em_bolt');
	}
}

function spells_em_bolt() : W3BoltProjectile
{
	var bolt 	: W3BoltProjectile;
	
	bolt = (W3BoltProjectile)theGame.GetEntityByTag( 'spells_em_bolt' );
	
	return bolt;
}


function Spells_IsInFistFight() : bool
{
	var enemies : array< CActor >;
	var i, j : int;
	var invent : CInventoryComponent;
	var weapons : array< SItemUniqueId >;
	
	if( thePlayer.IsInFistFightMiniGame() )
	{
		return true;
	}
	
	enemies = GetWitcherPlayer().GetEnemies();
	for( i=0; i<enemies.Size(); i+=1 )
	{
		weapons.Clear();
		invent = enemies[i].GetInventory();
		weapons = invent.GetHeldWeapons();
		
		for( j=0; j<weapons.Size(); j+=1 )
		{
			if( invent.IsItemFists( weapons[j] ) 
				&& invent.GetItemName( weapons[j] ) != 'fists_lightning' 
				&& invent.GetItemName( weapons[j] ) != 'fists_fire' 
				&& invent.GetItemName( weapons[j] ) != 'fists_lightning_lynx' 
				)
			{
				return true;
			}
		}
	}
	
	return false;
}

function getAnglePitchBetweenTwoVecsSpells( playerPos, targetPos : Vector, out pitch : float, out fHandPitch : float )
{
	var player 							: CPlayer = thePlayer;
	var target 							: CActor;
	var pos 							: Vector;
	var firstVec, secondVec, crossVec 	: Vector;
	
	pos = targetPos;
	pos.Z = playerPos.Z;
	
	firstVec = pos - playerPos;
	secondVec = targetPos - playerPos;
	
	crossVec = VecCross(VecNormalize(firstVec),VecNormalize(secondVec));
	
	pitch = VecGetAngleDegAroundAxis(firstVec,secondVec,crossVec);
	
	fHandPitch = pitch/90;
	
	if ( targetPos.Z < playerPos.Z )
	{
		fHandPitch *= -1;
		pitch *= -1;
	}
	
	//theGame.witcherLog.AddMessage("<font size=\"40\">" + pitch + "  " + fHandPitch + "</font>"  );
	
}

function spells_checkAttitude( actor : CActor ) : bool
{
	if ( !actor.IsAlive() )
	{
		return false;
	}
	if ( actor == thePlayer )
	{
		return false;
	}
	
	if ( FactsQuerySum( "geralt_was_fucking_sneaking" ) > 0 )
	{
		if ( ((CNewNPC) actor).GetNPCType() == ENGT_Guard )
		{
			return true;
		}
	}
	
	if ( thePlayer.GetAttitude( actor ) == AIA_Hostile )
	{
		return true;
	}
	if ( theGame.GetGlobalAttitude( actor.GetBaseAttitudeGroup(), 'player' ) == AIA_Hostile )
	{
		return true;
	}
	
	if ( theGame.GetGlobalAttitude( actor.GetBaseAttitudeGroup(), 'player' ) == AIA_Friendly )
	{
		return false;
	}
	if ( thePlayer.GetAttitude( actor ) == AIA_Friendly )
	{
		return false;
	}

	
	
	return false;

}

function spells_additionalStealthCheck( spell_name : name, state_name : name, alt : bool ) : bool 
{
	if ( alt )
	{
		return false;
	}

	if (   state_name == 'SwordRingSpells' 
	
		|| spell_name == 'moon_dagger' 
		|| spell_name == 'sand_pillars' 
		
		|| spell_name == 'light_source_spell' 
		|| spell_name == 'hybernation'
		
		//|| spell_name == 'death_from_behind' 
		|| spell_name == 'death_harbinger' 
		|| spell_name == 'ardent'
		
		|| spell_name == 'flame_of_dawn'
		|| spell_name == 'blade_of_winter'
		|| spell_name == 'blade_of_ulacile'
		|| spell_name == 'vampiric_flame'
		
		|| spell_name == 'stone_projectile'
		|| spell_name == 'iceentity_projectile'
		|| spell_name == 'fireflies'
		
		
		//|| spell_name == 'assassin_chain'
		//|| spell_name == 'poison_blade'
		//|| spell_name == 'ice_blade'
		//|| spell_name == 'theta_weapon'
		//|| spell_name == 'ephemeral_blades'
		//|| spell_name == 'ardat_bow' 
		//|| spell_name == 'hitokiri'
		//|| spell_name == 'zeitgeist' 
	)
	{
		return false;
	}
	
	return true;
}

function spells_removeStealthInappropriteSpells()
{
	SPGetFlameOfDawn_1().Spells_internalDestroySword();
	SPGetFlameOfDawn_2().Spells_internalDestroySword();
	SPGetWinterBlade_1().Spells_internalDestroySword();
	SPGetWinterBlade_2().Spells_internalDestroySword();
	SPGetUlacileBlade_1().Spells_internalDestroySword();
	SPGetUlacileBlade_2().Spells_internalDestroySword();
	SPGetVampiricFlame_1().Spells_internalDestroySword();
	SPGetVampiricFlame_2().Spells_internalDestroySword();
	
	theGame.GetEntityByTag( 'magic_light_source_spells' ).StopAllEffects();
	theGame.GetEntityByTag( 'magic_light_source_spells' ).DestroyAfter(3);
	theGame.GetEntityByTag( 'magic_light_source_spells' ).RemoveTag( 'magic_light_source_spells' );
	
	thePlayer.RemoveBuff( EET_LukatielSword );
}

function spells_notifyStealthInternal( spell_name : name )
{
	if (
		   spell_name != 'assassin_chain'
		&& spell_name != 'poison_blade'
		&& spell_name != 'ice_blade'
		&& spell_name != 'theta_weapon'
		&& spell_name != 'ephemeral_blades'
		&& spell_name != 'ardat_bow' 
		&& spell_name != 'hitokiri'
		&& spell_name != 'zeitgeist'
		&& spell_name != 'space_distort_spell'
		)
	{
		FactsAdd("magicSpellsCastBegan",, 1 );
	}
}

function randomLeftRightVector_Spells( node : CNode, minRadius, maxRadius : float ) : Vector
{
	var r							: float;
	var v0, vR, vL					: Vector;
	
	v0 = Vector( 0, 0, 0, 1);
	
	r = RandRangeF( maxRadius, minRadius );

	if ( RandF() <0.5 )
	{
		vR = node.GetWorldRight()*r;
	}
	else
	{
		vL = node.GetWorldRight()*r*-1;
	}
	
	v0 += vR;
	v0 += vL;
	
	return v0;
}


latent function Spells_ExplorationInit()
{
	var animsett						: SAnimatedComponentSlotAnimationSettings;

	if ( theGame.IsDialogOrCutscenePlaying() )
	{
		return;
	}

	if ( thePlayer.GetBehaviorGraphInstanceName() == 'SpellsBehaviorArdat' )
	{
		GetArdatBow().OnDeactivateBowSpells();
	
		animsett.blendIn = 1;
		animsett.blendOut = 1;
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_longsword_idle_right_2_sword_exploration_idle', 'PLAYER_SLOT', animsett );
		
		animsett.blendIn = 1;
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_longsword_idle_right_2_sword_exploration_idle', 'PLAYER_SLOT', animsett );

		Sleep( 0.05 / thePlayer.GetAnimationTimeMultiplier() );
		
		//thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', animsett );
	}
	
	if ( thePlayer.GetBehaviorGraphInstanceName() == 'SpellsSpearBehavior' )
	{
		animsett.blendIn = 1;
		animsett.blendOut = 1;
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_longsword_idle_right_2_sword_exploration_idle', 'PLAYER_SLOT', animsett );
		
		animsett.blendIn = 1;
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_longsword_idle_right_2_sword_exploration_idle', 'PLAYER_SLOT', animsett );

		Sleep( 0.05 / thePlayer.GetAnimationTimeMultiplier() );
		
		//thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', animsett );
	}
	
	if ( thePlayer.GetBehaviorGraphInstanceName() == 'SpellsSpearBehavior2HGrip' )
	{
		//theGame.witcherLog.AddMessage("Spells_ExplorationInit"  );
		SPGetSpiritualBlade().OnAttackHit();
	
		animsett.blendIn = 1;
		animsett.blendOut = 1;
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_longsword_idle_right_2_sword_exploration_idle', 'PLAYER_SLOT', animsett );
		
		animsett.blendIn = 1;
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_longsword_idle_right_2_sword_exploration_idle', 'PLAYER_SLOT', animsett );

		Sleep( 0.05 / thePlayer.GetAnimationTimeMultiplier() );
		
		//thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', animsett );
	}
}


function is_magic_item_quickslot_( n : name ) : bool
{
	var item_names 		: array<name>;
	
	item_names = GetMagicVigil().get_quickslot_item_names();
	
	if ( item_names.Contains( n ) )
	{
		return true;
	}

	return false;
}
function is_magic_item_quickslot_equipped() : bool
{
	var i 					: int;
	var item_names 		: array<name>;
	
	item_names = GetMagicVigil().get_quickslot_item_names();

	for( i=0; i<item_names.Size(); i+=1 )
	{
		if( GetWitcherPlayer().IsItemEquippedByName( item_names[i] ) )
		{		
			return true;
		}
	}

	return false;
}
function is_magic_item_trophy_( n : name ) : bool
{
	var item_names 		: array<name>;
	
	item_names = GetMagicVigil().get_trophy_item_names();
	
	if ( item_names.Contains( n ) )
	{
		return true;
	}

	return false;
}

function Spells_OldGame() : bool
{
	var ver : float;
	
	ver = GetMagicSpellsSpawner().gameVersion;
	
	if ( ver < 3 )
	{
		return true;
	}
	
	return false;
}

function SpellsCreateFXEntityAtPelvisTemp( temp : CEntityTemplate, attach : bool, actor : CActor ) : CEntity
{
	var boneName 			: name;
	var boneIndex 			: int;
	
	boneName = 'pelvis';
	boneIndex = actor.GetBoneIndex( boneName );		
	if( boneIndex == -1 )
	{
		boneName = 'k_pelvis_g';
	}
	
	return SpellsCreateFXEntityAtBoneTemp( temp, boneName, attach, actor );
}

function SpellsCreateFXEntityAtBoneTemp( temp : CEntityTemplate, boneName : name, attach : bool, actor : CActor ) : CEntity
{
	var template 			: CEntityTemplate;
	var boneRotation 		: EulerAngles;
	var bonePosition 		: Vector;
	var boneIndex 			: int;
	var fxEnt 				: CEntity;
	var arr 				: array<CEntityTemplate>;
	
	arr.Clear();
	arr.PushBack(temp);
	spells_checkRes( arr, "FXEntityAtBone" ); 
	
	//get bone
	boneIndex = actor.GetBoneIndex( boneName );		
	if( boneIndex == -1 )
	{
		Log("Spells: CreateFXEntityAtBone: FAIL: bone index" );
		return fxEnt;
	}
	
	//load resource
	if( !temp )
	{
		Log("Spells: CreateFXEntityAtBone: FAIL: template" );
		return fxEnt;
	}
	
	
	actor.GetBoneWorldPositionAndRotationByIndex( boneIndex, bonePosition, boneRotation );
	fxEnt = theGame.CreateEntity( temp, bonePosition, boneRotation );
	
	if( attach )
	{
		fxEnt.CreateAttachmentAtBoneWS( actor, boneName, bonePosition, boneRotation );
	}
	
	Log("Spells: CreateFXEntityAtBone: success" );
	
	return fxEnt;
}

