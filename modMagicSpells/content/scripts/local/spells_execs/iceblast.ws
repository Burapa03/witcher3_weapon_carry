state IceBlast in W3MagicVigil
{
	var damage_action			 						: W3DamageAction;
	var damage_value									: float;
	var actors 											: array<CActor>;
	var i												: int;
	var main_effect, effect_entity  					: CEntity;
	var target											: CActor; 
	var entities 										: array<CGameplayEntity>; 
	var position 										: Vector;
	var rotation 										: EulerAngles;
	var slotMatrix 										: Matrix;
	var energy_area   									: SpellsEnergyArea;
	var ents_destroy									: array< CEntity >;
	var duration										: float;
	var CustomEffect									: SCustomEffectParams;
	var castDir											: Vector;
	var targetPosition									: Vector;
	var fireball										: W3FireGnosisFireball;
	var boneRotation 									: EulerAngles;
	var bonePosition 									: Vector;
	var dummy											: CEntity;
	var dummy_proj                                      : W3EnergyDummy;
	var custom_anim										: name;
	var cast_hand										: CEntity;
	var vector_attach 									: Vector;
	var randRoll										: float;


	event OnEnterState( prevStateName : name )
	{
		if ( parent.act_signtype == ST_Axii )
		{
			if ( parent.actor && parent.actor.IsAlive() )
			{
				thePlayer.SetSlideTarget( parent.actor );
			}
			else
			{
				thePlayer.AddCustomOrientationTarget( OT_CameraOffset, 'MagicSpells' );
			}
		}
		else
		if ( !theGame.GetInGameConfigWrapper().GetVarValue('magic_spells_main', 'cast_to_camera') )
		{
			if ( !GetMagicVigil().IsAlt() )
			{
				if ( parent.actor && parent.actor.IsAlive() )
				{
					thePlayer.SetSlideTarget( parent.actor );
				}
				else
				{
					thePlayer.AddCustomOrientationTarget( OT_CameraOffset, 'MagicSpells' );
				}
			}
		}
		else
		{
			thePlayer.AddCustomOrientationTarget( OT_CameraOffset, 'MagicSpells' );
		}
		
		if ( parent.alternate )
		{
			thePlayer.PushState( 'camera_hack' );     
		}
		
		if ( parent.spell_name == 'ice_blade' )
		{
			ice_blade_spell();
		}
	}
	
	private entry function ice_blade_spell()
	{
		var IceSword						: SpellsIceSwordd;
		var effect_l						: CEntity;
	
		if ( parent.spell_name == 'ice_blade' && is_holding_sword_spells() )
		{
			if ( !theSound.SoundIsBankLoaded("magic_yennefer.bnk") )
			{
				theSound.SoundLoadBank( "magic_yennefer.bnk", true );
			}
			if ( !theSound.SoundIsBankLoaded("magic_sorceress.bnk") )
			{
				theSound.SoundLoadBank( "magic_sorceress.bnk", true );
			}
			
		
			GetMagicVigil().set_is_in_custom_anim ( true );
		
			thePlayer.PlayEffect('generic_spell_lh');
			thePlayer.StopEffect('generic_spell_lh');	
	
			parent.sett.blendIn = 0.5f;
			parent.sett.blendOut = 0.5f;
		
			//thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_mage_teleport_out_addCSpells', 'PLAYER_SLOT', parent.sett );
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_work_sword_sharpening_03', 'PLAYER_SLOT', parent.sett );
			
			Sleep( 0.7 / thePlayer.GetAnimationTimeMultiplier() );
			
			if ( !SPGetIceBlade_1() )
			{
				GetAssassinChain().Destroy();
				thePlayer.RemoveBuff( EET_LukatielSword );
				
				IceSword = (SpellsIceSwordd)theGame.CreateEntity( getQSSpawner().IceBlast.ice_blast_sword_0, thePlayer.GetWorldPosition() );
				IceSword.CreateAttachment( thePlayer, 'r_weapon', Vector( -0.01, 0, 0 ) );
				IceSword.AddTag('spells_blade_of_ice');
				IceSword.AddTag('spells_blade_of_ice_first');
			}
			else
			{
				SPGetIceBlade_1().Spells_internalDestroySword();
				SPGetIceBlade_2().Spells_internalDestroySword();
			}
			
			Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
		}
		
		parent.GotoState( 'Vigil_Dreaming' );
	}
	
	event OnCastSpellAnimation( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
	{
		if ( animEventName == 'cast_begin' )
		{
		}
		else if ( animEventName == 'cast_throw' )
		{
		}
		else if ( animEventName == 'cast_end' )
		{
			cast_spells_iceblast();
			parent.GotoState( 'Vigil_Dreaming' );
		}
	}
	
	private function cast_spells_iceblast()
	{
		var venom						: W3GreatSwampVenom;
		var effect1,effect2				: CEntity;
		var elactors					: array<CActor>;
		var elactor0,elactor1			: CActor;
		var meteorPosition				: Vector;
		var nbr, g						: int;
		var speed 						: float;
		var blastentity 				: W3IceBlastSpell;
		var marker					 	: CEntity;
		var randYaw						: float;
	
		if ( parent.spell_name == 'iceblast' )
		{
			if ( parent.actor && parent.actor.IsAlive() && spells_checkAttitude( parent.actor ) )
			{
				rotation 			= thePlayer.GetWorldRotation();
				targetPosition 	= parent.actor.GetWorldPosition();
				targetPosition.Z	+=2;
				//randYaw = RandRangeF( 180.0, -180.0 );
				//rotation.Yaw = randYaw;
				blastentity = (W3IceBlastSpell)theGame.CreateEntity( getQSSpawner().IceBlast.ice_blast, targetPosition, rotation );
				blastentity.Appear();
				
				//rotation = parent.actor.GetWorldRotation();
				effect1 = theGame.CreateEntity( getQSSpawner().IceBlast.ice_spikes_large, TraceFloor(targetPosition), rotation );
				effect1.DestroyAfter(30);
			
				Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
				thePlayer.SetCombatIdleStance( 1.f );
			}
		}
	}
	
	event OnLeaveState( nextStateName : name )
	{
	}
}

class SpellsIceSwordCone extends CProjectileTrajectory
{
	var fxEntity 						: CEntity;
	var comp 							: CEffectDummyComponent;
	var position 						: Vector;
	var position_0						: Vector;
	var position_1						: Vector;
	var outPosition					: Vector;
	var outNormal						: Vector;
	var position_init					: Vector;
	var i								: Int;
	var burn_ground					: CEntity;
	var temp							: string;
	var rotation 						: EulerAngles;
	var effect_name 					: name;
	var entities						: array<CGameplayEntity>;
	var entities_col					: array<CGameplayEntity>;
	var target 						: CActor;
	var targets 						: array<CActor>;
	var damage_action					: W3DamageAction;
	var damage_value					: float;
	var effect_entity					: CEntity;
	var slow 							: SCustomEffectParams;	
	
	event OnSpawned( spawnData : SEntitySpawnData )
	{
		AddTimer('check_for_targets_sword_aard_cone', 0.01, true );
	}
	
	timer function check_for_targets_sword_aard_cone ( dt : float, optional id : int)
	{
		FindGameplayEntitiesInCone( entities, GetWorldPosition() + GetWorldForward() * 3, VecHeading( GetWorldForward() * -1 ), 180, 5, 100 );
		if ( entities.Size() >0 )
		{
			for( i = 0; i < entities.Size(); i += 1 )
			{
				if ( !entities_col.Contains( entities[i] ) && !entities[i].HasTag('spells_custom_projs') )
				{
					entities_col.PushBack( entities[i] );
					
					target = (CActor)entities[i];
					if ( target && target != thePlayer && spells_checkAttitude( target ) && target.IsAlive() && target.GetDistanceFromGround( 1.5 ) < 1.0f )
					{
						damage_value = get_swords_damage_light();
						//theGame.witcherLog.AddMessage("damage " + damage_value );
						damage_value += damage_value * SPGetIceBlade_1().attMod; 
						//theGame.witcherLog.AddMessage("damage calc " + damage_value );
						
						damage_action =  new W3DamageAction in this;
						damage_action.Initialize(thePlayer,target,thePlayer,thePlayer.GetName()+"_sign",EHRT_None,CPS_Undefined,false, false, true, false );
						damage_action.SetProcessBuffsIfNoDamage(true);
						damage_action.SetHitReactionType(EHRT_Heavy);
						damage_action.SetHitEffect('');
						damage_action.SetHitEffect('', true );
						damage_action.SetHitEffect('', false, true);
						damage_action.SetHitEffect('', true, true);
						damage_action.SetHitAnimationPlayType(EAHA_Default);
						
						damage_action.AddDamage( theGame.params.DAMAGE_NAME_ELEMENTAL, sp_elem_dmg_mod() * damage_value );
						
						if ( RandF() <= 0.2 )
						{
							damage_action.AddEffectInfo( EET_Knockdown, 2 );
						}
						
						if ( spells_can_dismember( target ) )
						{
							damage_action.SetForceExplosionDismemberment();
						}
						
						theGame.damageMgr.ProcessAction( damage_action );
						delete damage_action;
						
						effect_entity = (CEntity)theGame.CreateEntity( SPGetIceBlade_1().pillarRes, TraceFloor( target.GetWorldPosition() ) /*+ Vector( 0, 0, -3 )*/, thePlayer.GetWorldRotation() );
						effect_entity.PlayEffect('attack');
						effect_entity.SoundEvent("monster_wildhunt_minion_ice_spike_out");
						effect_entity.DestroyAfter(5);
					}
				}
			}
		}
	}
	
	event OnRangeReached()
	{
		StopProjectile();
		RemoveTimer('check_for_targets_sword_aard_cone');
	}
}

statemachine class SpellsIceSwordd extends CGameplayEntity 
{	
	var addSword					: SpellsIceSwordd;
	var attachedToBlades			: bool;
	var attachedToSpear			: bool;
	var euler_attach				: EulerAngles;
	var comp_0, comp_1, comp_2	: CComponent;
	var timeInit					: float;
	var attachedToSPBlade			: bool;
	var euler_sword				: EulerAngles;
	var shieldIce					: bool;
	var pillarRes					: CEntityTemplate;
	var attMod						: float;
	
	function iceSwordRend()
	{
		var effect 				: CEntity;
		var rotation				: EulerAngles;
		var cone  					: SpellsIceSwordCone;
		var position				: Vector;
		var targetPosition		: Vector;
		
		var i 						: int;
		var damage_action 		: W3DamageAction;
		var damage_value			: float;
		var rendEff				: CEntity;
		var rendActors				: array<CActor>;
		var rendVictim				: CActor;
		
		attMod = thePlayer.GetSpecialAttackTimeRatio();
		
		pillarRes = getQSSpawner().IceBlast.ice_blast_sword_rend;
		
		position = TraceFloor( thePlayer.GetWorldPosition() + thePlayer.GetWorldForward()*2 );
		rotation = thePlayer.GetWorldRotation();
		rotation.Yaw += 180;
		effect = (CEntity)theGame.CreateEntity( pillarRes, position, rotation );
		effect.PlayEffect('main');
		effect.SoundEvent("monster_nazair_guard_combat_hits_ground");
		effect.DestroyAfter(5);
		
		rendActors = thePlayer.GetNPCsAndPlayersInCone(15, VecHeading(thePlayer.GetHeadingVector()), 150, 20, , FLAG_OnlyAliveActors );
		
		for( i = 0; i < rendActors.Size(); i += 1 )
		{
			rendVictim = rendActors[i];
			if ( spells_checkAttitude( rendVictim ) && rendVictim.GetDistanceFromGround( 1.5 ) < 1.0f )
			{
				damage_value = get_swords_damage_light();
				//theGame.witcherLog.AddMessage("damage " + damage_value );
				damage_value += damage_value * SPGetIceBlade_1().attMod; 
				//theGame.witcherLog.AddMessage("damage calc " + damage_value );
				
				damage_action =  new W3DamageAction in this;
				damage_action.Initialize(thePlayer,rendVictim,thePlayer,thePlayer.GetName()+"_sign",EHRT_None,CPS_Undefined,false, false, true, false );
				damage_action.SetProcessBuffsIfNoDamage(true);
				damage_action.SetHitReactionType(EHRT_Heavy);
				damage_action.SetHitEffect('');
				damage_action.SetHitEffect('', true );
				damage_action.SetHitEffect('', false, true);
				damage_action.SetHitEffect('', true, true);
				damage_action.SetHitAnimationPlayType(EAHA_Default);
				
				damage_action.AddDamage( theGame.params.DAMAGE_NAME_ELEMENTAL, sp_elem_dmg_mod() * damage_value );
				
				if ( RandF() <= 0.2 )
				{
					damage_action.AddEffectInfo( EET_Knockdown, 2 );
				}
				
				if ( spells_can_dismember( rendVictim ) )
				{
					damage_action.SetForceExplosionDismemberment();
				}
				
				theGame.damageMgr.ProcessAction( damage_action );
				delete damage_action;
				
				rendEff = (CEntity)theGame.CreateEntity( SPGetIceBlade_1().pillarRes, TraceFloor( rendVictim.GetWorldPosition() ) /*+ Vector( 0, 0, -3 )*/, thePlayer.GetWorldRotation() );
				rendEff.PlayEffect('attack');
				rendEff.SoundEvent("monster_wildhunt_minion_ice_spike_out");
				rendEff.DestroyAfter(5);
			}
		}
	}
	
	function Spells_internalDestroySword()
	{
		//theGame.witcherLog.AddMessage("Spells_internalDestroySword");
		if ( HasTag('spells_blade_of_ice_first') )
		{
			SPGetIceBlade_2().Spells_internalDestroySword();
		}
		if ( HasTag('spells_blade_of_ice_second') )
		{
			BreakAttachment();
			Teleport( Vector( 0, 0, 0 ) );
		}
		
		//GotoState('SpellsMeteorFireSword_StateEmpty');
		RemoveTag('spells_blade_of_ice_first');
		RemoveTag('spells_blade_of_ice_second');
		RemoveTimers();
		StopAllEffects();
		DestroyAfter(0.01);
		
		if ( shieldIce )
		{
			GetMagicAddCombat().createShield( false );	// debug spells
			//theGame.witcherLog.AddMessage("shieldIce Destroy");	// debug spells
			
			GetMagicAddCombat().theta_weapon.GetComponent('tip').SetScale( Vector( 1, 1, 1 ) );
			GetMagicAddCombat().theta_weapon.GetComponent('blade2').SetScale( Vector( 0, 0, 0 ) );
		}
		//SoundEvent("magic_sorceress_vfx_lightning_fx_loop_stop");
	}

	event OnSpawned( spawnData : SEntitySpawnData )
	{
		timeInit = EngineTimeToFloat( theGame.GetEngineTime() );
	
		if ( !theSound.SoundIsBankLoaded("ep2_mutations_02.bnk") )
		{
			theSound.SoundLoadBank( "ep2_mutations_02.bnk", true );
		}
		
		SPGetFlameOfDawn_1().Spells_internalDestroySword();
		SPGetFlameOfDawn_2().Spells_internalDestroySword();
		SPGetWinterBlade_1().Spells_internalDestroySword();
		SPGetWinterBlade_2().Spells_internalDestroySword();
		SPGetPoisonBlade_1().Spells_internalDestroySword();
		SPGetPoisonBlade_2().Spells_internalDestroySword();
		SPGetUlacileBlade_1().Spells_internalDestroySword();
		SPGetUlacileBlade_2().Spells_internalDestroySword();
		SPGetVampiricFlame_1().Spells_internalDestroySword();
		SPGetVampiricFlame_2().Spells_internalDestroySword();
		
		AddTimer('initScale', 0.001, true );
		
		PlayEffectSingle('smoke');
		
		//SoundEvent("magic_sorceress_vfx_lightning_fx_loop_start");
		
	}
	
	timer function initScale(deltaTime : float, id : int) 
	{
		comp_2 = this.GetComponent('2');
		if( comp_2 )
		{
			comp_2.SetScale( Vector( 0,		0,		0 	) );
			AddTimer('watcher', 0.01, true );
			RemoveTimer('initScale');
			//theGame.witcherLog.AddMessage("rescaled" + ":  " + ( EngineTimeToFloat( theGame.GetEngineTime() ) - timeInit ) );
		}
	}
	
	timer function watcher(deltaTime : float, id : int) 
	{
		if ( HasTag('spells_blade_of_ice_first') )
		{
			if ( GetMagicAddCombat().active && GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Blades' )
			{	
				if ( !attachedToBlades && !SPGetIceBlade_2() && !attachedToSpear && !attachedToSPBlade )
				{
					//theGame.witcherLog.AddMessage("attachedToBlades");
				
					attachedToBlades = true;
					
					euler_attach.Roll = 0;
					euler_attach.Pitch = 0;
					euler_attach.Yaw = -180;
				
					addSword = (SpellsIceSwordd)theGame.CreateEntity( getQSSpawner().IceBlast.ice_blast_sword_0, thePlayer.GetWorldPosition() );
					addSword.CreateAttachment( GetMagicAddCombat().l_bladeA, 'trail', Vector( 0, 0, -0.6 ), euler_attach );
					addSword.AddTag('spells_blade_of_ice_second');
					
					BreakAttachment();
					CreateAttachment( GetMagicAddCombat().r_blade, 'trail', Vector( 0, 0, -0.6 ), euler_attach );
					
					PlayEffectSingle('smoke');
				}
			}
			else
			{	
				if ( attachedToBlades )
				{
					//theGame.witcherLog.AddMessage("attachedToBlades NO");
				
					attachedToBlades = false;
					
					SPGetIceBlade_2().Spells_internalDestroySword();
					
					BreakAttachment();
					CreateAttachment( thePlayer, 'r_weapon' );
					
					PlayEffectSingle('smoke');
				}
			}
			
			if ( GetMagicAddCombat().active && GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Spear' )
			{	
				if ( !attachedToSpear && !attachedToBlades )
				{
					//theGame.witcherLog.AddMessage("attachedToSpear");
			
					attachedToSpear = true;
			
					BreakAttachment();
					
					CreateAttachment( GetMagicAddCombat().theta_weapon );
					
					comp_0 = this.GetComponent('0');
					comp_1 = this.GetComponent('1');
					//comp_2 = this.GetComponent('2');
					
					comp_0.SetScale( Vector( 0,		0,		0	) );
					comp_1.SetScale( Vector( 0,		0,		0 	) );
					//comp_2.SetScale( Vector( 3, 1, 0.8 ) );
					GetMagicAddCombat().theta_weapon.GetComponent('tip').SetScale( Vector( 0, 0, 0 ) );
					GetMagicAddCombat().theta_weapon.GetComponent('blade2').SetScale( Vector( 1.5, 2, 1 ) );
					
					StopAllEffects();
					PlayEffectSingle('smoke2');
				}
				
				if ( !shieldIce )
				{
					shieldIce = true;
					GetMagicAddCombat().createShield( true ); 		// debug spells
					//theGame.witcherLog.AddMessage("shieldIce");		// debug spells
				}
			}
			else
			{
				if ( attachedToSpear )
				{
					//theGame.witcherLog.AddMessage("attachedToSpear NO");
				
					attachedToSpear = false;
					
					BreakAttachment();
					CreateAttachment( thePlayer, 'r_weapon', Vector( -0.01, 0, 0 ) );
					
					comp_0 = this.GetComponent('0');
					comp_1 = this.GetComponent('1');
					//comp_2 = this.GetComponent('2');
					
					comp_0.SetScale( Vector( 1, 	1, 		0.5 ) );
					comp_1.SetScale( Vector( 1.5, 	0.5, 	0.5 ) );
					//comp_2.SetScale( Vector( 0,		0,		0 	) );
					GetMagicAddCombat().theta_weapon.GetComponent('tip').SetScale( Vector( 1, 1, 1 ) );
					GetMagicAddCombat().theta_weapon.GetComponent('blade2').SetScale( Vector( 0, 0, 0 ) );
					
					StopAllEffects();
					PlayEffectSingle('smoke');
				}
			}
			
			
			if ( SPGetSpiritualBlade().active )
			{
				if ( !attachedToSPBlade )
				{
					//theGame.witcherLog.AddMessage("attachedToSPBlade YES");
				
					attachedToSPBlade = true;
				
					BreakAttachment();
					euler_sword.Roll = -6; euler_sword.Pitch = 0; euler_sword.Yaw = 0; 
					
					CreateAttachment( SPGetSpiritualBlade(),  , Vector( 0, 0, 0.35 ), euler_sword );
					
					PlayEffectSingle('smoke');
				}
			}
			else
			{	
				if ( attachedToSPBlade )
				{
					//theGame.witcherLog.AddMessage("attachedToSPBlade NO");
				
					attachedToSPBlade = false;
					
					BreakAttachment();
					CreateAttachment( thePlayer, 'r_weapon' );
					
					PlayEffectSingle('smoke');
				}
			}
		}
		
		if (
				( !is_holding_sword_spells() && !thePlayer.GetWeaponHolster().IsOnTheMiddleOfHolstering() )
			||	thePlayer.GetCurrentStateName() == 'CombatFists' 
			||	thePlayer.IsSwimming()
			//|| 	thePlayer.GetWeaponHolster().IsOnTheMiddleOfHolstering()
			||	thePlayer.HasBuff( EET_LukatielSword )
			|| 	GetAssassinChain()
			//||	GetMagicVigil().is_inside_energy
			//|| 	GetMagicVigil().is_inside_veil
			|| 	GetBloodForm()
			|| 	thePlayer.IsUsingBoat()
			//|| 	thePlayer.IsUsingHorse()
			|| 	thePlayer.IsUsingVehicle()
			||	thePlayer.GetCurrentStateName()== 'Meditation' 
			|| 	thePlayer.GetCurrentStateName()== 'MeditationWaiting' 
			|| 	thePlayer.GetCurrentStateName()== 'W3EEMeditation' 
			||	thePlayer.GetCurrentStateName()== 'AlchemyBrewing'
			)
		{
			SPGetIceBlade_1().Spells_internalDestroySword();
			SPGetIceBlade_2().Spells_internalDestroySword();
		}
	}
}
function SPGetIceBlade_1() : SpellsIceSwordd
{
	var sword 			 : SpellsIceSwordd;
	
	sword = (SpellsIceSwordd)theGame.GetEntityByTag( 'spells_blade_of_ice_first' );
	return sword;
}
function SPGetIceBlade_2() : SpellsIceSwordd
{
	var sword 			 : SpellsIceSwordd;
	
	sword = (SpellsIceSwordd)theGame.GetEntityByTag( 'spells_blade_of_ice_second' );
	return sword;
}
