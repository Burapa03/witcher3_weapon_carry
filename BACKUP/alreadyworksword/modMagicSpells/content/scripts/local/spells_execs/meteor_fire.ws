state MeteorFire in W3MagicVigil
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
		
		if ( parent.spell_name == 'flame_of_dawn' )
		{
			flame_of_dawn_spell();
		}
	}
	
	private entry function flame_of_dawn_spell()
	{
		var flameOfDawn					: SpellsMeteorFireSword;
	
		if ( parent.spell_name == 'flame_of_dawn' && is_holding_sword_spells() )
		{
			if ( !theSound.SoundIsBankLoaded("fx_fire.bnk") )
			{
				theSound.SoundLoadBank( "fx_fire.bnk", true );
			}
		
			GetMagicVigil().set_is_in_custom_anim ( true );
		
			thePlayer.PlayEffect('generic_spell_lh');
			thePlayer.StopEffect('generic_spell_lh');	
		
			parent.sett.blendIn = 0.5f;
			parent.sett.blendOut = 0.5f;
		
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_work_sword_sharpening_03', 'PLAYER_SLOT', parent.sett );
			
			Sleep( 0.7 / thePlayer.GetAnimationTimeMultiplier() );
			
			if ( !SPGetFlameOfDawn_1() )
			{
				GetAssassinChain().Destroy();
				thePlayer.RemoveBuff( EET_LukatielSword );
				
				flameOfDawn = (SpellsMeteorFireSword)theGame.CreateEntity( getQSSpawner().MeteorFire.meteorite_fire_sword, thePlayer.GetWorldPosition() );
				flameOfDawn.CreateAttachment( thePlayer, 'r_weapon' );
				flameOfDawn.AddTag('spells_meteorfire_sword');
				flameOfDawn.AddTag('spells_meteorfire_sword_first');
			}
			else
			{
				SPGetFlameOfDawn_1().Spells_internalDestroySword();
				SPGetFlameOfDawn_2().Spells_internalDestroySword();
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
			cast_spells_meteorfire();
			parent.GotoState( 'Vigil_Dreaming' );
		}
	}
	
	private function cast_spells_meteorfire()
	{
		var venom						: W3GreatSwampVenom;
		var effect1,effect2				: CEntity;
		var elactors					: array<CActor>;
		var elactor0,elactor1			: CActor;
		var meteorPosition				: Vector;
		var nbr, g						: int;
		var speed 						: float;
		var meteorEntity 				: W3MeteorFireSpells;
		var marker					 	: CEntity;
	
		if ( parent.spell_name == 'meteor_fire' )
		{
			if ( parent.actor && parent.actor.IsAlive() && spells_checkAttitude( parent.actor ) )
			{
				if ( ((CNewNPC) parent.actor).IsInInterior() )
				{
					theGame.GetGuiManager().ShowNotification( GetLocStringByKeyExt( "menu_cannot_perform_action_here" ),, true );
				}
				else
				{
					nbr = Clamp(Max( 1,( RoundMath( GetMagicVigil().get_magic_spellpower() * 100 ) / 50 ) ), 1, 6 );
					
					//theGame.witcherLog.AddMessage("NUMBER   :   " + nbr );
					
					for ( g=0; g < nbr; g += 1 )
					{
						if (g==0)
						{
							targetPosition = parent.actor.GetWorldPosition();
						}
						else if ( g!=0 )
						{
							targetPosition = parent.actor.GetWorldPosition();
							if( RandF() <= 0.5 )
							{
								targetPosition.X += RandRange( 5, 2);
								targetPosition.Y += RandRange( 5, 2);
							}
							else
							{
								targetPosition.X -= 2;
								targetPosition.Y -= 2;
							}
						}
						
						meteorPosition = targetPosition;
						meteorPosition.Z += 30;
						
						meteorEntity = ( W3MeteorFireSpells )theGame.CreateEntity( getQSSpawner().MeteorFire.meteorite_fire, meteorPosition );
						meteorEntity.Init(thePlayer);
						meteorEntity.PlayEffect('smoke');
						speed = 25;
						if ( g==0 )
						{
							speed = 20;
						}
						else if( g!=0 )
						{
							speed = 10 + RandRange( 20 );
						}
						meteorEntity.ShootProjectileAtPosition( 0, speed, targetPosition, 500 );
						
						marker = theGame.CreateEntity( getQSSpawner().MeteorFire.q403_marker, targetPosition, EulerAngles(0,0,0) );
						marker.StopAllEffectsAfter(2);
						marker.DestroyAfter(5);
					}	
					
					Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
					thePlayer.SetCombatIdleStance( 1.f );
				}
			}
		}
	}
	
	event OnLeaveState( nextStateName : name )
	{
	}
}


class SpellsMeteorFireSwordCone extends CProjectileTrajectory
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
		FindGameplayEntitiesInCone( entities, GetWorldPosition() + GetWorldForward() * 3, VecHeading( GetWorldForward() * -1 ), 180, 4, 100 );
		if ( entities.Size() >0 )
		{
			for( i = 0; i < entities.Size(); i += 1 )
			{
				if ( !entities_col.Contains( entities[i] ) && !entities[i].HasTag('spells_custom_projs') )
				{
					entities_col.PushBack( entities[i] );
					
					target = (CActor)entities[i];
					if ( target && target != thePlayer && spells_checkAttitude( target ) && target.IsAlive() && target.GetDistanceFromGround( 1.5 ) < 1.5f )
					{
						damage_value = get_swords_damage_light();
						//theGame.witcherLog.AddMessage("damage " + damage_value );
						damage_value += damage_value * SPGetFlameOfDawn_1().attMod; 
						//theGame.witcherLog.AddMessage("damage calc " + damage_value );
						
						damage_action =  new W3DamageAction in this;
						damage_action.Initialize(thePlayer,target,thePlayer,thePlayer.GetName()+"_sign",EHRT_None,CPS_Undefined,false, false, true, false );
						damage_action.SetProcessBuffsIfNoDamage(true);
						damage_action.SetHitReactionType(EHRT_Heavy);
						damage_action.SetHitEffect('igni_cone_hit', false, false);
						damage_action.SetHitEffect('igni_cone_hit', true, false);
						damage_action.SetHitAnimationPlayType(EAHA_Default);
						
						damage_action.AddDamage( theGame.params.DAMAGE_NAME_FIRE, sp_fire_dmg_mod() * damage_value );
						
						if ( RandF() <= 0.2 )
						{
							damage_action.AddEffectInfo( EET_Burning, 2 );
						}
						
						if ( spells_can_dismember( target ) )
						{
							damage_action.SetForceExplosionDismemberment();
						}
						
						theGame.damageMgr.ProcessAction( damage_action );
						delete damage_action;
						
						position = TraceFloor( target.GetWorldPosition() );
						
						effect_entity = (CEntity)theGame.CreateEntity( SPGetFlameOfDawn_1().pillarRes, position /*+ Vector( 0, 0, -1 )*/, thePlayer.GetWorldRotation() );
						effect_entity.PlayEffect('attack');
						effect_entity.PlayEffect('attack2');
						//effect_entity.SoundEvent("sign_igni_charge_begin");
						effect_entity.SoundEvent("fx_fire_geralt_fire_hit");
						effect_entity.SoundEvent("fx_fire_geralt_fire_hit");
						effect_entity.SoundEvent("fx_fire_geralt_fire_hit");
						effect_entity.DestroyAfter(5);
						
						effect_entity = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.fire_gnosis_effects, true, target );
						effect_entity.PlayEffect( 'flame' );
						effect_entity.DestroyAfter(5);
						
						theGame.GetSurfacePostFX().AddSurfacePostFXGroup(position, 0.3f, 4, 1.f, 2.f, 1 );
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

statemachine class SpellsMeteorFireSword extends CGameplayEntity 
{	
	var addSword					: SpellsMeteorFireSword;
	var attachedToBlades			: bool;
	var attachedToSPBlade			: bool;
	var euler_sword				: EulerAngles;
	var effectActive				: bool;
	var pillarRes					: CEntityTemplate;
	var attMod						: float;
	
	function meteorFireRend()
	{
		var effect 				: CEntity;
		var rotation				: EulerAngles;
		var cone  					: SpellsMeteorFireSwordCone;
		var position				: Vector;
		var targetPosition		: Vector;
		
		attMod = thePlayer.GetSpecialAttackTimeRatio();
		
		pillarRes = getQSSpawner().MeteorFire.meteorite_fire_sword_rend;
		
		position = TraceFloor( thePlayer.GetWorldPosition() + thePlayer.GetWorldForward()*2 );
		rotation = thePlayer.GetWorldRotation();
		rotation.Yaw += 180;
		effect = (CEntity)theGame.CreateEntity( pillarRes, position, rotation );
		effect.PlayEffect('main');
		effect.SoundEvent("fx_fire_geralt_fire_hit");
		effect.DestroyAfter(5);
		
		targetPosition = position + thePlayer.GetHeadingVector() * 11;
		cone = (SpellsMeteorFireSwordCone)theGame.CreateEntity( getQSSpawner().MeteorFire.meteorite_fire_sword_rend_cone, position );
		cone.AddTag( 'spells_custom_projs' );
		cone.Init(thePlayer);
		cone.ShootProjectileAtPosition(0,	15, targetPosition, 11 );
		cone.DestroyAfter(10);
		
	}
	
	function Spells_internalDestroySword()
	{
		//theGame.witcherLog.AddMessage("Spells_internalDestroySword");
		if ( HasTag('spells_meteorfire_sword_first') )
		{
			SPGetFlameOfDawn_2().Spells_internalDestroySword();
		}
		if ( HasTag('spells_meteorfire_sword_second') )
		{
			BreakAttachment();
			Teleport( Vector( 0, 0, 0 ) );
		}
		
		//GotoState('SpellsMeteorFireSword_StateEmpty');
		RemoveTag('spells_meteorfire_sword_first');
		RemoveTag('spells_meteorfire_sword_second');
		RemoveTimers();
		StopAllEffects();
		DestroyAfter(3);
		
		SoundEvent("fx_monster_nest_fire_small_stop");
	}

	event OnSpawned( spawnData : SEntitySpawnData )
	{
		SPGetUlacileBlade_1().Spells_internalDestroySword();
		SPGetUlacileBlade_2().Spells_internalDestroySword();
		SPGetWinterBlade_1().Spells_internalDestroySword();
		SPGetWinterBlade_2().Spells_internalDestroySword();
		SPGetPoisonBlade_1().Spells_internalDestroySword();
		SPGetPoisonBlade_2().Spells_internalDestroySword();
		SPGetIceBlade_1().Spells_internalDestroySword();
		SPGetIceBlade_2().Spells_internalDestroySword();
		SPGetVampiricFlame_1().Spells_internalDestroySword();
		SPGetVampiricFlame_2().Spells_internalDestroySword();
		
		AddTimer('watcher', 0.01, true );
		AddTimer('play_effect', 0.2, true );
		effectActive = true;
		
		SoundEvent("fx_monster_nest_fire_small_start");
	}
	
	timer function goto_state(deltaTime : float, id : int) 
	{
		if ( HasTag('spells_meteorfire_sword_first') )
		{
			GotoState('SpellsMeteorFireSword_State');
		}
	}
	
	timer function play_effect(deltaTime : float, id : int) 
	{
		PlayEffect('1');
		//PlayEffect('2');
		if ( GetMagicAddCombat().active && GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Spear' && HasTag('spells_meteorfire_sword_first') )
		{
			PlayEffect('1_1');
			//PlayEffect('2_2');
		}
	}
	
	timer function watcher(deltaTime : float, id : int) 
	{
		if ( effectActive && ( GetMagicVigil().dodge_lock || SPGetSpiritualBlade().sakuraEmpbrace ) )
		{
			effectActive = false;
			DestroyAllEffects();
			RemoveTimer('play_effect');
		}
		if ( !effectActive && !GetMagicVigil().dodge_lock && !SPGetSpiritualBlade().sakuraEmpbrace )
		{
			effectActive = true;
			AddTimer('play_effect', 0.2, true );
		}
		
	
		if ( HasTag('spells_meteorfire_sword_first') )
		{
			if ( GetMagicAddCombat().active && GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Blades' )
			{	
				if ( !attachedToBlades && !SPGetFlameOfDawn_2() && !attachedToSPBlade )
				{
					//theGame.witcherLog.AddMessage("attachedToBlades YES");
				
					attachedToBlades = true;
				
					addSword = (SpellsMeteorFireSword)theGame.CreateEntity( getQSSpawner().MeteorFire.meteorite_fire_sword, thePlayer.GetWorldPosition() );
					addSword.CreateAttachment( GetMagicAddCombat().l_bladeA, 'trail', Vector( 0, 0, -0.6 ) );
					addSword.AddTag('spells_meteorfire_sword_second');
					
					BreakAttachment();
					CreateAttachment( GetMagicAddCombat().r_blade, 'trail', Vector( 0, 0, -0.6 ) );
				}
			}
			else
			{	
				if ( attachedToBlades )
				{
					//theGame.witcherLog.AddMessage("attachedToBlades NO");
				
					attachedToBlades = false;
					
					SPGetFlameOfDawn_2().Spells_internalDestroySword();
					
					BreakAttachment();
					CreateAttachment( thePlayer, 'r_weapon' );
				}
			}
			
			if ( SPGetSpiritualBlade().active )
			{
				if ( !attachedToSPBlade )
				{
					//theGame.witcherLog.AddMessage("attachedToSPBlade YES");
				
					attachedToSPBlade = true;
				
					BreakAttachment();
					euler_sword.Roll = -11; euler_sword.Pitch = 0; euler_sword.Yaw = 0; 
					
					CreateAttachment( SPGetSpiritualBlade(),  , Vector( 0.03, 0, 0.45 ), euler_sword );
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
			SPGetFlameOfDawn_1().Spells_internalDestroySword();
			SPGetFlameOfDawn_2().Spells_internalDestroySword();
		}
	}
}
function SPGetFlameOfDawn_1() : SpellsMeteorFireSword
{
	var sword 			 : SpellsMeteorFireSword;
	
	sword = (SpellsMeteorFireSword)theGame.GetEntityByTag( 'spells_meteorfire_sword_first' );
	return sword;
}
function SPGetFlameOfDawn_2() : SpellsMeteorFireSword
{
	var sword 			 : SpellsMeteorFireSword;
	
	sword = (SpellsMeteorFireSword)theGame.GetEntityByTag( 'spells_meteorfire_sword_second' );
	return sword;
}
