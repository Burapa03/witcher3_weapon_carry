statemachine class W3MagicDreamer extends CGameplayEntity
{
	var active										: bool;
	var hand_effects_active							: bool;
	var hand_effects								: name;
	var currentsign									: ESignType;
	var original_setting							: bool;
	var should_revert_setting						: bool;
	var swordless_state_name						: name;
	var swordless_spell_name						: name;
	var sett 										: SAnimatedComponentSlotAnimationSettings;
	var leftanim									: bool;
	var can_cast_swordless_animation				: bool;
	var can_cast_swordless_guard					: bool;
	var actor, actor_ag								: CActor;
	var actor_init                                  : CActor;
	var apply_item_hack								: bool;
	var magicalSword								: SPSwordlessMagicalSword;
	var magicalSwordAard							: CEntity;
	var magicalSwordIsAttacking						: bool;
	var meleeInProgress								: bool;
	var canLeaveMelee								: bool;

	event OnSwordlessMeleeStart()
	{
		magicalSwordIsAttacking = true;
	}

	event OnSwordlessMeleeEnd()
	{ 
		deal_melee_damage_swordless_spells();
	
		magicalSwordIsAttacking = false;
		
		GetMagicVigil().set_swordless_walk_interrupt(true);
		can_cast_swordless_animation = true;
	}

	event OnDestroyed()
	{
	}
	event OnSpawned( spawnData : SEntitySpawnData )
	{
	}
	
	function init_swordless_spells()
	{
		createMagicalSword();
	
		should_revert_setting = false;
		active = true;
		//theGame.witcherLog.AddMessage("SWORDLESS INIT   "  );
		
		register_swordless_input_spells();
		
		original_setting = theGame.GetInGameConfigWrapper().GetVarValue('Gameplay', 'DisableAutomaticSwordSheathe');
		if ( !original_setting )
		{
			theGame.GetInGameConfigWrapper().SetVarValue('Gameplay', 'DisableAutomaticSwordSheathe', "true" );
			should_revert_setting = true;
		}
		
		GotoState('Dreamer_Waiting');
	}
	
	event OnSwordless_Dodge( action : SInputAction )
	{
		if ( IsPressed(action) && GetMagicVigil().GetCurrentStateName() != 'Spell_New_Roll' )
		{
			//theGame.witcherLog.AddMessage("Swordless_Dodge");
		
			if ( GetMagicVigil().alternate )
			{
				GetMagicVigil().PushState( 'Vigil_Dreaming' );
			}
			if ( GetMagicVigil().is_in_custom_anim )
			{
				thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT' );
				PushState('Dreamer_Waiting');
				
				GetMagicVigil().PushState( 'Vigil_Dreaming' );
			}
			
			if ( magicalSword.currentlyActive )
			{
				thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT' );
				PushState('Dreamer_Waiting');
			}
			
			GetMagicVigil().AddTimer( 'spells_dodge', 0.01f);
			
			magicalSword.forceDeInit();
		}
	}
	
	event OnSwordless_Roll( action : SInputAction )
	{
	
		if ( IsPressed(action) && GetMagicVigil().GetCurrentStateName() == 'Spell_New_Roll' && GetMagicVigil().can_interrupt_newroll )
		{
			GetMagicVigil().cancel_new_roll( true );
			GetMagicVigil().AddTimer( 'spells_roll', 0.01f);
			
			magicalSword.forceDeInit();
		}
		else
		if ( IsPressed(action) && GetMagicVigil().GetCurrentStateName() != 'Spell_New_Roll' )
		{
			//theGame.witcherLog.AddMessage("Swordless_Roll");
		
			if ( GetMagicVigil().alternate )
			{
				GetMagicVigil().PushState( 'Vigil_Dreaming' );
			}
			if ( GetMagicVigil().is_in_custom_anim )
			{
				thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT' );
				PushState('Dreamer_Waiting');
				
				GetMagicVigil().PushState( 'Vigil_Dreaming' );
			}
			
			if ( magicalSword.currentlyActive )
			{
				thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT' );
				PushState('Dreamer_Waiting');
			}
			
			GetMagicVigil().AddTimer( 'spells_roll', 0.01f);
			
			magicalSword.forceDeInit();
		}
	}
	
	event OnSwordless_Guard( action : SInputAction )
	{
		if ( IsPressed(action) )
		{
			//theGame.witcherLog.AddMessage("Swordless_Guard");
			if ( GetMagicVigil().GetCurrentStateName() == 'Spell_New_Roll' )
			{
				GetMagicVigil().cancel_new_roll();
			}
		
			if ( GetMagicVigil().alternate )
			{
				GetMagicVigil().PushState( 'Vigil_Dreaming' );
			}
			
			if ( thePlayer.GetBehaviorVariable ( 'IsCastingSign' ) == 0 && thePlayer.GetBIsInputAllowed() && !GetWitcherPlayer().IsCastingSign() && can_cast_swordless_guard ) 
			{
				swordless_state_name = 'Swordless_guard';
				swordless_spell_name = 'guard_spell';
				PushState( 'Dreamer_Casting' );
				
				if ( GetMagicVigil().is_in_custom_anim )
				{
					GetMagicVigil().PushState( 'Vigil_Dreaming' );
				}
			}
		}
	}
	
	event OnSwordless_AttackLight( action : SInputAction )
	{
		if ( IsPressed(action) )
		{
			//theGame.witcherLog.AddMessage("Swordless_AttackLight");
			if ( GetMagicVigil().GetCurrentStateName() == 'Spell_New_Roll' )
			{
				GetMagicVigil().cancel_new_roll();
			}
			
			
			if ( GetMagicVigil().alternate )
			{
				GetMagicVigil().PushState( 'Vigil_Dreaming' );
			}
			
			if ( can_cast_swordless( false ) )
			{
				swordless_state_name = 'Swordless_AttackLight';
				PushState( 'Dreamer_Casting' );
				
				if ( GetMagicVigil().is_in_custom_anim )
				{
					GetMagicVigil().PushState( 'Vigil_Dreaming' );
				}
			}
		}
	}
	event OnSwordless_AttackLight2( action : SInputAction )
	{
		var switchAttack : bool;
		
		switchAttack = ShouldSwitchAttack();
		
	
		if ( IsPressed(action) )
		{
			//theGame.witcherLog.AddMessage("Swordless_AttackLight");
			
			if ( switchAttack )
			{
				heavy_attack_swordless_spells();
			}
			else
			{
				if ( GetMagicVigil().GetCurrentStateName() == 'Spell_New_Roll' )
				{
					GetMagicVigil().cancel_new_roll();
				}
			
				if ( GetMagicVigil().alternate )
				{
					GetMagicVigil().PushState( 'Vigil_Dreaming' );
				}
				
				if ( can_cast_swordless( false ) )
				{
					swordless_state_name = 'Swordless_AttackLight';
					PushState( 'Dreamer_Casting' );
				
					if ( GetMagicVigil().is_in_custom_anim )
					{
						GetMagicVigil().PushState( 'Vigil_Dreaming' );
					}
				}
			}
		}
	}
	private function ShouldSwitchAttack():bool
	{
		var outKeys : array<EInputKey>;	
		
		if ( theInput.LastUsedPCInput() )
		{		
			theInput.GetPCKeysForAction('PCAlternate',outKeys);
			if ( outKeys.Size() > 0 )
			{
				if ( theInput.IsActionPressed('PCAlternate') )
				{
					return true;
				}
			}
		}
		return false;
	}
	
	
	event OnSwordless_AttackHeavy( action : SInputAction )
	{
		if ( IsPressed(action) )
		{
			//theGame.witcherLog.AddMessage("Swordless_AttackHeavy");
			
			heavy_attack_swordless_spells();
		}
	}
	event OnSwordless_AttackHeavy2( action : SInputAction )
	{
		if ( IsPressed(action) )
		{
			//theGame.witcherLog.AddMessage("Swordless_AttackHeavy");
			
			heavy_attack_swordless_spells();
		}
	}
	function heavy_attack_swordless_spells()
	{
			
		if ( GetMagicVigil().GetCurrentStateName() == 'Spell_New_Roll' )
		{
			GetMagicVigil().cancel_new_roll();
		}

		if ( GetMagicVigil().alternate )
		{
			GetMagicVigil().PushState( 'Vigil_Dreaming' );
		}
		
		if ( can_cast_swordless( true ) )
		{
			swordless_state_name = 'Swordless_AttackHeavy';
			PushState( 'Dreamer_Casting' );
			
			if ( GetMagicVigil().is_in_custom_anim )
			{
				GetMagicVigil().PushState( 'Vigil_Dreaming' );
			}
		}
	}
	
	event OnSwordless_AttackLightSpecialAlt( action : SInputAction )
	{
		performSpecialSwordlessSpells( action, false ); 	
	}
	event OnSwordless_AttackHeavySpecialAlt( action : SInputAction )
	{
		performSpecialSwordlessSpells( action, true );	
	}
	
	function performSpecialSwordlessSpells( action : SInputAction, isHeavy : bool )
	{
		var switchAttack : bool;
		
		
		switchAttack = ShouldSwitchAttack();
		
		if ( !theInput.LastUsedPCInput() )
		{
		}
		else
		if ( IsPressed(action) )
		{
			//theGame.witcherLog.AddMessage( "performSpecialSwordlessSpells"  ); 
			
			if ( thePlayer.IsCiri() )
			{
			}
			else
			{
				if ( switchAttack != isHeavy ) 
				{
					OnSwordless_AttackHeavySpecial(action);
				}
				else
				{
					OnSwordless_AttackLightSpecial(action);
				}
			}
		}
		else
		if ( IsReleased(action) )
		{
			OnSwordless_AttackHeavySpecial(action);
			OnSwordless_AttackLightSpecial(action);
		}
	}
	
	event OnSwordless_AttackLightSpecial( action : SInputAction )
	{
		Swordless_AttackMeleeSpecial( action, 'attackMeleeLight' );
		//theGame.witcherLog.AddMessage( "OnSwordless_AttackLightSpecial"  );
	}
	
	event OnSwordless_AttackHeavySpecial( action : SInputAction )
	{
		Swordless_AttackMeleeSpecial( action, 'attackMeleeHeavy' );
		//theGame.witcherLog.AddMessage( "OnSwordless_AttackHeavySpecial"  ); 
	}
	
	function Swordless_AttackMeleeSpecial( action : SInputAction, spellName : name )
	{
		var act 		: EStaminaActionType;
		//theGame.witcherLog.AddMessage( "Swordless_AttackMeleeSpecial"  );
	
		if ( IsReleased( action )  )
		{
			//GotoState('Dreamer_Waiting');
			canLeaveMelee = true;
			return;
		}
	
		if ( IsPressed(action) )
		{
				//theGame.witcherLog.AddMessage("IsPressed"  );
		
			canLeaveMelee = false;
		
			if ( GetMagicVigil().GetCurrentStateName() == 'Spell_New_Roll' )
			{
				GetMagicVigil().cancel_new_roll();
			}
			
			if ( GetMagicVigil().alternate )
			{
				GetMagicVigil().PushState( 'Vigil_Dreaming' );
			}
			
			if ( spellName == 'attackMeleeLight' ) { act = ESAT_HeavyAttack; }	else { act = ESAT_HeavyAttack; }
			
			if ( can_cast_swordless_melee( act ) && can_cast_swordless_guard /*&& !magicalSwordIsAttacking*/ && GetCurrentStateName() != 'Swordless_AttackMelee' )
			{
				//theGame.witcherLog.AddMessage("Swordless_AttackMelee"  );
			
				swordless_state_name = 'Swordless_AttackMelee';
				swordless_spell_name = spellName;
				PushState( 'Dreamer_Casting' );
				
				if ( GetMagicVigil().is_in_custom_anim )
				{
					GetMagicVigil().PushState( 'Vigil_Dreaming' );
				}
			}
		}
	}
	
	timer function attack( deltaTime : float , id : int)
	{
			//AddTimer('rotate_towards_target_swordless', 0.01, true );
	
			//thePlayer.SetupCombatAction( EBAT_HeavyAttack, BS_Released );
			sett.blendIn = 0.3f;
			sett.blendOut = 0.5f;
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_geralt_sword_attack_fast_1_lp_40ms', 'PLAYER_SLOT', sett );
			
			// 	dlc\dlc_shadesofiron\data\items\weapons\realmblade\goyen_blade.w2ent 		scale 0.7, 1, 1.3
			//	dlc\dlc_shadesofiron\data\items\weapons\oathblade\oathblade_nier.w2ent
			//	dlc\dlc_shadesofiron\data\items\weapons\haoma\haoma.w2ent					scale 1, 1, 1.1	 z: 0; roll: -8
			//	dlc\dlc_shadesofiron\data\items\weapons\flameborn\flameborn.w2ent
			//	dlc\dlc_shadesofiron\data\items\weapons\dragonbane\dragonbane.w2ent			scale 1.5,1,1 z: -0.1	axii
			//	dlc\dlc_shadesofiron\data\items\weapons\doomblade\doomblade.w2ent
			// 	dlc\dlc_shadesofiron\data\items\weapons\crownbreaker\crownbreaker.w2ent
			//	dlc\dlc_shadesofiron\data\items\weapons\blooddusk\blooddusk.w2ent
			//	dlc\dlc_shadesofiron\data\items\weapons\beastcutter\beastcutter_nier.w2ent
			//	dlc\dlc_shadesofiron\data\items\weapons\ares\ares.w2ent
			
			//	items\weapons\additional\long_metal_pole_01.w2ent							scale 1, 1, 0.4; x: 0, y: 0, z: 0
			//	items\weapons\additional\blackjack_01.w2ent
			//	
			
			
			//	man_npc_2hhalberd_attack_04_rp_spells
			
			//	man_npc_2hhammer_attack_02_rp_spells
			
			//	man_npc_2hhammer_attack_03_rp_spells
			
			//	man_npc_2haxe_attack_01_lp_spells
			//	man_npc_2haxe_attack_01_rp_spells
			
			//	man_npc_2haxe_attack_02_lp_spells
			//	man_npc_2haxe_attack_03_lp_spells
			
			//	man_mage_melee_attack_02_addCSpells
	}
	
	function createMagicalSword()
	{
		magicalSword = (SPSwordlessMagicalSword)theGame.CreateEntity( getQSSpawner().Swordless.magicalsword, thePlayer.GetWorldPosition() );
	}
	
	timer function raise_event_hack_start( deltaTime : float , id : int)
	{
		thePlayer.SetBehaviorVariable( 'SelectedItemL', (int)UI_Torch, true );	
		thePlayer.RaiseEvent( 'ItemUseL' );
		thePlayer.SetUsableItemLtransitionAllowed ( false );
		apply_item_hack = true;
	}
	
	timer function raise_event_hack_end( deltaTime : float , id : int)
	{
		if ( theGame.IsDialogOrCutscenePlaying() )
		{
			AddTimer('raise_event_hack_end_failsafe', 0.1, true );
		}
		else
		{
			thePlayer.RaiseEvent('ItemEndL');
			apply_item_hack = false;
		}
	}
	timer function raise_event_hack_end_failsafe( deltaTime : float , id : int)
	{
		if ( !theGame.IsDialogOrCutscenePlaying() )
		{
			RemoveTimer('raise_event_hack_end_failsafe');
			
			thePlayer.RaiseEvent('ItemEndL');
			apply_item_hack = false;
		}
	}
	
	timer function rotate_towards_target_swordless( deltaTime : float , id : int)
	{
		var movementAdjustor 														: CMovementAdjustor;
		var ticket_spell	 														: SMovementAdjustmentRequestTicket;	
		var tmpactor																: CActor;
		
		tmpactor = (CActor)thePlayer.GetDisplayTarget();
		
		if ( tmpactor && spells_checkAttitude( (CActor)thePlayer.GetDisplayTarget() ))
		{
			actor = tmpactor;
		}
		
		if ( actor_ag )
		{
			actor = actor_ag;
		}
		
		if ( actor )
		{
			movementAdjustor = thePlayer.GetMovingAgentComponent().GetMovementAdjustor();
			ticket_spell = movementAdjustor.CreateNewRequest( 'Spells_rotation_swordless');
			movementAdjustor.MaxRotationAdjustmentSpeed( ticket_spell, 750 );
			movementAdjustor.MaxLocationAdjustmentSpeed( ticket_spell, 750 );
			movementAdjustor.RotateTowards( ticket_spell, actor );
		}
	}
	
	timer function rotate_towards_camera_swordless( deltaTime : float , id : int)
	{
		var movementAdjustor 														: CMovementAdjustor;
		var ticket_spell	 														: SMovementAdjustmentRequestTicket;	
		
		if ( GetCurrentStateName() == 'Swordless_AttackMelee' )
		{
			movementAdjustor = thePlayer.GetMovingAgentComponent().GetMovementAdjustor();
			ticket_spell = movementAdjustor.CreateNewRequest( 'Spells_rotation_swordless');
			movementAdjustor.MaxRotationAdjustmentSpeed( ticket_spell, 500 );
			movementAdjustor.MaxLocationAdjustmentSpeed( ticket_spell, 500 );
			movementAdjustor.RotateTo( ticket_spell, VecHeading( theCamera.GetCameraDirection() ) );
		}
		else
		{
			RemoveTimer( 'rotate_towards_camera_swordless' );
		}
	}
	
	timer function find_target_ag( deltaTime : float , id : int)
	{
		var movementAdjustor 														: CMovementAdjustor;
		var ticket_spell	 														: SMovementAdjustmentRequestTicket;	
		var tmpactor																: CActor;
		
		tmpactor = (CActor)thePlayer.GetDisplayTarget();
		
		if ( tmpactor && spells_checkAttitude( (CActor)thePlayer.GetDisplayTarget() ) )
		{
			actor_ag = tmpactor;
		}
		
		if ( actor_ag )
		{
			RemoveTimer('find_target_ag');
		}
	}
	
	function swordless_hand_effects()
	{
		if ( hand_effects_active && GetMagicVigil().dodge_lock )
		{
			GetMagicEffectLeft().DestroyEffect( hand_effects );
			GetMagicEffectRight().DestroyEffect( hand_effects );
			hand_effects_active = false;
		}
	
		if ( currentsign != GetWitcherPlayer().GetEquippedSign() )
		{
			hand_effects_active = false;
			GetMagicEffectLeft().StopEffect( hand_effects );
			GetMagicEffectRight().StopEffect( hand_effects );
		}
		currentsign = GetWitcherPlayer().GetEquippedSign();
		
		if ( !hand_effects_active && !GetMagicVigil().dodge_lock )
		{
			switch( currentsign )
			{
				case ST_Igni:
					{
						hand_effects = 'swordless_igni';
					}
					break;
			
				case ST_Axii:
					{
						hand_effects = 'swordless_axii';
					}
					break;
				
				case ST_Aard:
					{
						hand_effects = 'swordless_aard';
					}
					break;
				
				case ST_Quen:
					{
						hand_effects = 'swordless_quen';
					}
					break;
				
				case ST_Yrden:
					{
						hand_effects = 'swordless_yrden';
					}
					break;
					
				default:		
					break;
			}
			
			GetMagicEffectLeft().PlayEffect( hand_effects );
			GetMagicEffectRight().PlayEffect( hand_effects );
			hand_effects_active = true;
		}
	}
}


function can_cast_swordless( heavy : bool ) : bool
{
	if ( thePlayer.GetStat( BCS_Stamina ) >= calc_stamina_swordless_spells( heavy ) && thePlayer.GetBehaviorVariable ( 'IsCastingSign' ) == 0  )
	{
		if ( thePlayer.GetBIsInputAllowed() && !GetWitcherPlayer().IsCastingSign() && GetMagicDreamer().can_cast_swordless_animation && !GetMagicDreamer().magicalSwordIsAttacking ) 
		{
			return true;
		}
		else
		{
			return false;
		}
	}
	else
	{
		return false;
	}
}

function can_cast_swordless_melee( act : EStaminaActionType ) : bool
{
	if ( thePlayer.HasStaminaToUseAction( act ) && thePlayer.GetBehaviorVariable ( 'IsCastingSign' ) == 0  )
	{
		if ( thePlayer.GetBIsInputAllowed() && !GetWitcherPlayer().IsCastingSign() ) 
		{
			return true;
		}
		else
		{
			return false;
		}
	}
	else
	{
		return false;
	}
}

function calc_stamina_swordless_spells( heavy : Bool, optional sign : ESignType ) : Float
{
	var value 		: Float;
	var sign_type  	: ESignType;

	if ( !heavy )
	{
		value = 7;
	}
	else
	{
		value = 15;
	}
	
	if ( sign != ST_None)
	{
		sign_type = sign;
	}
	else
	{
		sign_type = GetWitcherPlayer().GetEquippedSign();
	}
	switch( sign_type )
	{
		case ST_Igni:
			{
				if ( !heavy )
				{
				}
				else
				{
					value = 4;
				}
			}
			break;
	
		case ST_Axii:
			{
				if ( !heavy )
				{
				}
				else
				{
					value = 25;
				}
			}
			break;
		
		case ST_Aard:
			{
				if ( !heavy )
				{
				}
				else
				{
					value = 4;
				}
			}
			break;
		
		case ST_Quen:
			{
				if ( !heavy )
				{
				}
				else
				{
					value = 25;
				}
			}
			break;
		
		case ST_Yrden:
			{
				if ( !heavy )
				{
				}
				else
				{
				}
			}
			break;
			
		default:		
			break;
	}
	
	value += value * get_stamina_cost_mult_swordless(); 
	
	return value;
}

function drain_stamina_swordless_spells( sign : ESignType, heavy : Bool )
{
	var value : Float;
	var delay : Float;
	var focus : SAbilityAttributeValue;
	
	//delay = 0.5;

	if ( !heavy )
	{
		delay = 1;
	}
	else
	{
		delay = 3;
	}
	
	delay += delay * get_stamina_delay_mult_swordless(); 
	
	GetWitcherPlayer().DrainStamina( ESAT_FixedValue, calc_stamina_swordless_spells( heavy, sign ), delay );
	
	focus = thePlayer.GetAttributeValue('focus_gain');
	if ( thePlayer.CanUseSkill(S_Sword_s20) )
	{
		focus += thePlayer.GetSkillAttributeValue(S_Sword_s20, 'focus_gain', false, true) * thePlayer.GetSkillLevel(S_Sword_s20);
	}
	thePlayer.GainStat(BCS_Focus, 0.1f * (1 + CalculateAttributeValue(focus)) );	
	
	thePlayer.SetCombatIdleStance( 1.f );
}


function deal_damage_swordless_spells( sign : ESkill, victim : CActor, dmg_mult : Float, damageName : name, heavy : Bool )
{
	var dmg_action                  : W3DamageAction;
	var spellpower 					: SAbilityAttributeValue;
	var damage, MULT				: Float;
	var victimsand					: CNewNPC;	
	var fxEntity					: CEntity;
	var chance						: Float;
	var dmgtype_mult				: Float;
	
	if ( !theSound.SoundIsBankLoaded("ep2_mutations_02.bnk") )
	{
		theSound.SoundLoadBank( "ep2_mutations_02.bnk", false );
	}
	
	victimsand = (CNewNPC)victim;
	
	dmg_action = new W3DamageAction in NULL;
	dmg_action.Initialize(thePlayer,victim,NULL,thePlayer.GetName()+"_sign",EHRT_None,CPS_Undefined,false,false,true,false);	
	dmg_action.SetProcessBuffsIfNoDamage(true);
	
	dmg_action.SetHitReactionType(EHRT_None, false);
	
	dmg_action.SetHitEffect('');
	dmg_action.SetHitEffect('', true );
	dmg_action.SetHitEffect('', false, true);
	dmg_action.SetHitEffect('', true, true);
	
	MULT = get_player_level_swordless();
	
	if ( dmg_mult != 0 )
	{
		if ( !heavy )
		{
			dmg_mult = MULT;
			chance = 0.2;
			if ( sign == S_Magic_5 )
			{
				//dmg_action.AddEffectInfo( EET_Stagger );
				dmg_action.SetHitReactionType(EHRT_Heavy);
			}
			if ( sign == S_Magic_1 )
			{
				//dmg_action.AddEffectInfo( EET_Stagger );
				dmg_action.SetHitReactionType(EHRT_Light);
				//dmg_mult *= 1.2;
			}
			else
			{
				if( RandF() <= 0.3 )
				{
					dmg_action.SetHitReactionType(EHRT_Light);
				}
			}
		}
		else
		{
			dmg_mult = MULT * 1.6 ;
			chance = 0.4;
			dmg_action.SetHitReactionType(EHRT_Heavy);
			
			if ( sign == S_Magic_3 || sign == S_Magic_5 )
			{
				//dmg_action.AddEffectInfo( EET_Stagger );
			}
		}
		
		if ( sign == S_Magic_4 && heavy )
		{
			dmg_action.SetHitReactionType( EHRT_None );
			dmg_mult = MULT * 0.4 ;
		}
		if ( sign == S_Magic_1 && heavy )
		{
			dmg_mult = MULT * 0.4 ;
			dmg_action.SetHitReactionType( EHRT_Heavy );
			//if ( !victim.HasBuff( EET_Stagger ) )
			//{
				//dmg_action.AddEffectInfo( EET_Stagger );
			//}
		}
		if ( sign == S_Magic_2 && heavy )
		{
			chance = 0.05;
			dmg_mult = MULT * 0.4 ;
			dmg_action.SetHitReactionType( EHRT_Heavy );
			//if ( !victim.HasBuff( EET_Stagger ) )
			//{
				//dmg_action.AddEffectInfo( EET_Stagger );
			//}
		}
	}
	
	damage = thePlayer.GetLevel()*dmg_mult;
	damage += damage * get_spellpower_spells( false, sign) * get_spellpower_mult();
	damage += damage * get_overall_mult();
	
	if(	victim.UsesEssence() )
	{	
		damage += damage * get_monsters_mult();
	}
	
	if ( theGame.GetInGameConfigWrapper().GetVarValue('magic_spells', 'spells_rand_dmg') )
	{
		damage *= RandRangeF(1.1, 0.9);
	}
	
	if( RandF() <= chance )
	{
		if ( damageName == theGame.params.DAMAGE_NAME_FORCE )
		{	
			if ( !heavy )
			{
				dmg_action.SetHitReactionType(EHRT_None);
				dmg_action.AddEffectInfo( EET_Knockdown, ( spellpower.valueMultiplicative+1 ) * 2 );  
			}
		}
	
		if ( damageName == theGame.params.DAMAGE_NAME_FIRE )
		{	
			if ( !victim.HasBuff( EET_Burning ) )
			{
				if ( heavy )
				{
					dmg_action.victim.PlayEffect('fire_hit');
				}
				dmg_action.AddEffectInfo( EET_Burning, 1.5 );  
			}
		}
		
		if ( damageName == theGame.params.DAMAGE_NAME_FROST )
		{	
			if ( !heavy )
			{
				dmg_action.AddEffectInfo( EET_SlowdownFrost, 3 );  
			}
			else
			{
				if ( RandF() <= 0.5 )
				{
					dmg_action.AddEffectInfo( EET_SlowdownFrost, 4 );  
				}
				else
				{
					dmg_action.AddEffectInfo( EET_Frozen, 	3 ); 
				}
			}
		}
	}
	
	/*
	if ( heavy || RandF() <= 0.1 )
	{
		dmg_action.SetForceExplosionDismemberment();
	}
	*/
	
	if ( spells_can_dismember( victim ) )
	{
		dmg_action.SetForceExplosionDismemberment();
	}
	
	if ( damageName == theGame.params.DAMAGE_NAME_FROST )
	{			dmgtype_mult = sp_frost_dmg_mod();		}
	if ( damageName == theGame.params.DAMAGE_NAME_SHOCK )
	{			dmgtype_mult = sp_shock_dmg_mod();		}
	if ( damageName == theGame.params.DAMAGE_NAME_FORCE )
	{			dmgtype_mult = sp_force_dmg_mod();		}
	if ( damageName == theGame.params.DAMAGE_NAME_FIRE  )
	{			dmgtype_mult = sp_fire_dmg_mod();		}
	
	dmg_action.AddDamage( damageName, damage * dmgtype_mult );
	
	theGame.damageMgr.ProcessAction( dmg_action );
	delete dmg_action;
	
	if( !victim.IsAlive() )
	{
		if ( sign == S_Magic_1 )
		{
			if ( heavy )
			{
				fxEntity = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.swordless_hits, true, victim );
				fxEntity.PlayEffect( 'hit_aard_proj' );
				fxEntity.PlayEffect( 'hit_aard_proj2' );
				fxEntity.PlayEffect( 'hit_aard_proj_f' );
				fxEntity.StopEffect( 'hit_aard_proj_f' );
				fxEntity.SoundEvent("ep2_mutations_02_critical_death");
				fxEntity.DestroyAfter(5);
			}
			else
			{
				fxEntity = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.swordless_hits, true, victim );
				fxEntity.PlayEffect( 'hit_aard_proj2' );
				fxEntity.SoundEvent("ep2_mutations_02_critical_hit");
				fxEntity.DestroyAfter(5);
			}
		}
		
		if ( sign == S_Magic_3 )
		{
			if ( heavy )
			{
				fxEntity = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.mutation_2_explode, false, victim );
				fxEntity.PlayEffect( 'mutation_2_yrden' );
				fxEntity.DestroyAfter(5);
			}
			else
			{
				fxEntity = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.mutation2_critical, true, victim );
				fxEntity.PlayEffect( 'critical_yrden' );
				fxEntity.DestroyAfter(5);
			}
		}
		if ( sign == S_Magic_2 )
		{
			if ( heavy )
			{
				fxEntity = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.mutation_2_explode, false, victim );
				fxEntity.PlayEffect( 'mutation_2_igni' );
				fxEntity.DestroyAfter(5);
			}
			else
			{
				fxEntity = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.mutation2_critical, true, victim );
				fxEntity.PlayEffect( 'critical_igni' );
				fxEntity.DestroyAfter(5);
			}
		}
		if ( sign == S_Magic_4 )
		{
			if ( heavy )
			{
				fxEntity = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.mutation_2_explode, false, victim );
				fxEntity.PlayEffect( 'mutation_2_quen' );
				fxEntity.DestroyAfter(5);
			}
			else
			{
				fxEntity = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.mutation2_critical, true, victim );
				fxEntity.PlayEffect( 'critical_quen' );
				fxEntity.DestroyAfter(5);
			}
		}
	}
}

function deal_melee_damage_swordless_spells()
{
	var i 							: int;
	var action 						: W3DamageAction;
	var dmgtype_mult, damage		: Float;
	var damageName					: name;
	var targets						: array<CActor>;
	var target						: CActor;
	var posPL, posAct				: Vector;
	var mult 						: float;
	var effect						: CEntity;
	var bonePosition				: Vector;
	var boneRotation, rotation		: EulerAngles;
	
	if ( GetMagicDreamer().swordless_spell_name == 'attackMeleeLight'  )
	{
		//FindGameplayEntitiesInCone( targets, thePlayer.GetWorldPosition(), VecHeading( thePlayer.GetWorldForward() ), 240, 1.8, 999 );
		targets = thePlayer.GetNPCsAndPlayersInCone( 1.9, VecHeading(thePlayer.GetHeadingVector()), 240, 20, , FLAG_OnlyAliveActors);
		posPL = thePlayer.GetWorldPosition();
		posPL.Z += 0.8;
		for( i=targets.Size()-1; i>=0; i-=1)
		//for( i=0; i<targets.Size(); i+=1 )
		{	
			posAct = targets[i].GetWorldPosition();
			if ( AbsF( posAct.Z - posPL.Z ) > 2.5 )
			{
				targets.EraseFast( i );
			}
			
			if ( !spells_checkAttitude( (CActor)targets[i] ) )
			{
				targets.EraseFast( i );
			}
		}
		
		mult = 1;
	}
	else if ( GetMagicDreamer().swordless_spell_name == 'attackMeleeHeavy' )
	{
		//FindGameplayEntitiesInCone( targets, thePlayer.GetWorldPosition(), VecHeading( thePlayer.GetWorldForward() ), 20, 1.8, 999 );
		targets = thePlayer.GetNPCsAndPlayersInCone( 1.9, VecHeading(thePlayer.GetHeadingVector()), 20, 20, , FLAG_Attitude_Hostile + FLAG_OnlyAliveActors);
		posPL = thePlayer.GetWorldPosition();
		posPL.Z += 0.8;
		for( i=targets.Size()-1; i>=0; i-=1)
		//for( i=0; i<targets.Size(); i+=1 )
		{	
			posAct = targets[i].GetWorldPosition();
			if ( AbsF( posAct.Z - posPL.Z ) > 2.5 )
			{
				targets.EraseFast( i );
			}
			
			if ( !spells_checkAttitude( (CActor)targets[i] ) )
			{
				targets.EraseFast( i );
			}
		}
		
		mult = 1.35;
	}
	
	for( i=0; i<targets.Size(); i+=1 )
	{	
		target = (CActor)targets[i];
	
		action = new W3DamageAction in theGame.damageMgr;
		action.Initialize( thePlayer, target, NULL, thePlayer.GetName()+"_sign", EHRT_Heavy, CPS_Undefined, false, false, true, false );
		action.SetProcessBuffsIfNoDamage(true);
		action.SetCanPlayHitParticle( true );
		action.SetHitAnimationPlayType(EAHA_Default);

		switch( GetMagicDreamer().magicalSword.currentsign )
		{
			case ST_Igni:
				{
					damageName = theGame.params.DAMAGE_NAME_FIRE;
					
					effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.swordless_hits, true, target );
					effect.PlayEffect( 'igni_slash_hit' );
					effect.DestroyAfter(5);
					
					effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.wintersouls_effects, true, target );
					effect.PlayEffect( 'winter_shield_hit_actor_sound' );
					effect.StopEffect( 'winter_shield_hit_actor_sound' );
					effect.DestroyAfter(5);
				}
				break;
			case ST_Axii:
				{
					damageName = theGame.params.DAMAGE_NAME_FROST;
					
					target.GetBoneWorldPositionAndRotationByIndex( target.GetTorsoBoneIndex(), bonePosition, boneRotation );
					rotation = GetMagicDreamer().magicalSword.GetWorldRotation();
					effect = theGame.CreateEntity( getQSSpawner().CommonSpells.assassin_dodge, bonePosition, rotation );
					effect.PlayEffect('assassin_slash_aard');
					effect.DestroyAfter(3);
					
					effect.SoundEvent("cmb_play_hit_heavy");
					
				}
				break;
			case ST_Aard:
				{
					damageName = theGame.params.DAMAGE_NAME_FORCE;
					
					effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.swordless_hits, true, target );
					effect.PlayEffect( 'aard_proj_hit' );
					effect.DestroyAfter(5);
					
					effect.SoundEvent("cmb_play_hit_heavy");
				}
				break;
			case ST_Quen:
				{
					damageName = theGame.params.DAMAGE_NAME_SHOCK;
					
					effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.explosions, true, target );
					effect.PlayEffect( 'old_gods_hit_swordless' );
					effect.SoundEvent("magic_yennefer_cast");
					effect.DestroyAfter(5);
				}
				break;
			case ST_Yrden:
				{
					damageName = theGame.params.DAMAGE_NAME_SHOCK;
					
					effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.sword_ring_small_effects, true, target );
					effect.PlayEffect( 'yrden_shock_cut' );
					effect.SoundEvent("sign_yrden_shock_activate");
					effect.DestroyAfter(5);
				}
				break;
			default:		
				break;
		}

		if ( damageName == theGame.params.DAMAGE_NAME_FROST )
		{			dmgtype_mult = sp_frost_dmg_mod();		}
		if ( damageName == theGame.params.DAMAGE_NAME_SHOCK )
		{			dmgtype_mult = sp_shock_dmg_mod();		}
		if ( damageName == theGame.params.DAMAGE_NAME_FORCE )
		{			dmgtype_mult = sp_force_dmg_mod();		}
		if ( damageName == theGame.params.DAMAGE_NAME_FIRE  )
		{			dmgtype_mult = sp_fire_dmg_mod();		}


		damage = thePlayer.GetLevel() * get_player_level_swordless();
		damage += damage * get_spellpower_spells( false, SignEnumToSkillEnum( GetMagicDreamer().magicalSword.currentsign ) ) * get_spellpower_mult();
		damage += damage * get_overall_mult();
		damage *= 1.15;
		damage *= mult;
		
		if(	target.UsesEssence() )
		{	
			damage += damage * get_monsters_mult();
		}
		
		if ( theGame.GetInGameConfigWrapper().GetVarValue('magic_spells', 'spells_rand_dmg') )
		{
			damage *= RandRangeF(1.1, 0.9);
		}

		action.AddDamage( damageName, damage * dmgtype_mult );

		if ( spells_can_dismember( target ) )
		{
			action.SetForceExplosionDismemberment();
		}
		
		theGame.damageMgr.ProcessAction( action );
		delete action;
	}
	
	if ( thePlayer.GetStaminaActionCost( ESAT_HeavyAttack ) <= 0 )
	{
		GetWitcherPlayer().DrainStamina( ESAT_FixedValue, 10, 0.5 );
	}
	
	thePlayer.GainStat(BCS_Focus, 0.1f * ( 1 + CalculateAttributeValue( GetWitcherPlayer().GetAttributeValue('focus_gain') ) ) );
	
	//theGame.witcherLog.AddMessage( GetMagicDreamer().magicalSword.currentsign + " | " + damageName + " | " + GetMagicDreamer().swordless_spell_name );
}
/*
function drain_stamina_swordless_spells( sign : ESignType, heavy : Bool )
{
	var value : Float;
	var delay : Float;
	var focus : SAbilityAttributeValue;
	
	//delay = 0.5;

	if ( !heavy )
	{
		delay = 1;
	}
	else
	{
		delay = 3;
	}
	
	delay += delay * get_stamina_delay_mult_swordless(); 
	
	GetWitcherPlayer().DrainStamina( ESAT_FixedValue, calc_stamina_swordless_spells( heavy, sign ), delay );
	
	focus = thePlayer.GetAttributeValue('focus_gain');
	if ( thePlayer.CanUseSkill(S_Sword_s20) )
	{
		focus += thePlayer.GetSkillAttributeValue(S_Sword_s20, 'focus_gain', false, true) * thePlayer.GetSkillLevel(S_Sword_s20);
	}
	thePlayer.GainStat(BCS_Focus, 0.1f * (1 + CalculateAttributeValue(focus)) );	
	
	thePlayer.SetCombatIdleStance( 1.f );
}
*/