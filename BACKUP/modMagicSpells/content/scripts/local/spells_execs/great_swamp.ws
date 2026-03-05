state GreatSwampSpells in W3MagicVigil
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
	var swamp_trap   									: W3GreatSwampTrap;
	var ents_destroy									: array< CEntity >;
	var duration										: float;
	var CustomEffect									: SCustomEffectParams;
	var castDir											: Vector;
	var targetPosition									: Vector;
	var fireball										: W3FireGnosisFireball;
	var boneRotation 									: EulerAngles;
	var bonePosition 									: Vector;
	var dummy											: CEntity;
	var dummy_proj                                      : W3GreatSwampDummy;
	var custom_anim										: name;
	var cast_hand										: CEntity;
	var vector_attach 									: Vector;


	event OnEnterState( prevStateName : name )
	{
		if ( !theSound.SoundIsBankLoaded("monster_golem_dao.bnk") )
		{
			theSound.SoundLoadBank( "monster_golem_dao.bnk", false );
		}
		if ( !theSound.SoundIsBankLoaded("magic_sorceress.bnk") )
		{
			theSound.SoundLoadBank( "magic_sorceress.bnk", false );
		}
		if ( !theSound.SoundIsBankLoaded("monster_scolopendromorph.bnk") )
		{
			theSound.SoundLoadBank( "monster_scolopendromorph.bnk", false );
		}
	
	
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
		
		
		if ( parent.spell_name == 'poison_blade' )
		{
			blade_of_poison_spell();
		}
		else
		if ( parent.spell_name == 'great_swamp_venom' )
		{
			cast_spells_axii_greatswamp_init();
		}
	}
	
	private entry function blade_of_poison_spell()
	{
		var PoisonSword						: SpellsGreatSwampPoisonSword;
		var effect_l						: CEntity;
	
		if ( parent.spell_name == 'poison_blade' && is_holding_sword_spells() )
		{
			GetMagicVigil().set_is_in_custom_anim ( true );
		
			thePlayer.PlayEffect('generic_spell_lh');
			thePlayer.StopEffect('generic_spell_lh');	
	
			parent.sett.blendIn = 0.5f;
			parent.sett.blendOut = 0.5f;
		
			//thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_mage_teleport_out_addCSpells', 'PLAYER_SLOT', parent.sett );
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_work_sword_sharpening_03', 'PLAYER_SLOT', parent.sett );
			
			Sleep( 0.7 / thePlayer.GetAnimationTimeMultiplier() );
			
			if ( !SPGetPoisonBlade_1() )
			{
				GetAssassinChain().Destroy();
				thePlayer.RemoveBuff( EET_LukatielSword );
				
				PoisonSword = (SpellsGreatSwampPoisonSword)theGame.CreateEntity( getQSSpawner().GreatSwampSpells.great_swamp_sword, thePlayer.GetWorldPosition() );
				PoisonSword.CreateAttachment( thePlayer, 'r_weapon' );
				PoisonSword.AddTag('spells_blade_of_poison');
				PoisonSword.AddTag('spells_blade_of_poison_first');
			}
			else
			{
				SPGetPoisonBlade_1().Spells_internalDestroySword();
				SPGetPoisonBlade_2().Spells_internalDestroySword();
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
			cast_spells_swamp();
			thePlayer.RemoveCustomOrientationTarget( 'MagicSpells' );
		}
		else if ( animEventName == 'cast_end' )
		{
			cast_spells_axii_swamp();
			parent.GotoState( 'Vigil_Dreaming' );
		}
	}
	
	private function cast_spells_swamp()
	{
		switch( parent.spell_name )
		{
			case 'great_swamp_trap':
				{
					theGame.GetEntitiesByTag('great_swamp_trap_spells',ents_destroy);
					for( i=0; i<ents_destroy.Size(); i+=1 )
					{
						ents_destroy[i].AddTimer('destroy_swamp_trap',0.0f);
					} 	
						
					if ( parent.actor && parent.actor.IsAlive() && parent.actor.IsOnGround() && spells_checkAttitude( parent.actor )  )
					{
						position = parent.actor.GetWorldPosition();
					}
					else
					{
						position = thePlayer.GetWorldPosition() + thePlayer.GetWorldForward()*3;
						position = find_position_spells( position );
					}
						
					rotation = thePlayer.GetWorldRotation();
					
					duration = 10;
					duration += duration * ( GetMagicVigil().get_magic_spellpower() * 0.5 );
					
					parent.templatename = "dlc\magicspellsrev\data\entities\great_swamp_trap.w2ent";
						
					swamp_trap = (W3GreatSwampTrap)theGame.CreateEntity( getQSSpawner().GreatSwampSpells.great_swamp_trap, TraceFloor( position ), rotation );
					swamp_trap.AddTimer('destroy_swamp_trap', duration );
					swamp_trap.AddTag('great_swamp_trap_spells');
					swamp_trap.AddTag( 'spells_from_sign' );
					
					Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
				}

				break;
			case 'great_swamp_stream':
				{
					parent.templatename = "dlc\magicspellsrev\data\entities\great_swamp.w2ent";
					
					main_effect = (CEntity)theGame.CreateEntity( getQSSpawner().GreatSwampSpells.great_swamp, thePlayer.GetWorldPosition() );
					main_effect.PlayEffect('great_swamp_stream');
					main_effect.CreateAttachment( thePlayer, 'l_weapon');
					main_effect.AddTag('spells_alt_stream');
					
					parent.stamina_cost = CalculateAttributeValue( GetWitcherPlayer().GetSkillAttributeValue( parent.signskill, 'stamina_cost_per_sec', false, true ) * 0.5 );
					parent.stamina_cost += parent.stamina_cost * get_stamina_cost_mult_streams(); 
					
					parent.stamina_delay = CalculateAttributeValue( GetWitcherPlayer().GetSkillAttributeValue( parent.signskill, 'stamina_delay', false, true ) );
					parent.stamina_delay += parent.stamina_delay * get_stamina_delay_mult(); 
					
					register_cancel_input_spells();
					
					cast_spells_stream_swamp();
				}

				break;
			case 'great_swamp_cone':
				{
					thePlayer.CalcEntitySlotMatrix('l_weapon', slotMatrix);
					position = MatrixGetTranslation(slotMatrix);
					rotation = MatrixGetRotation(slotMatrix);
						
					castDir 		= MatrixGetAxisX( slotMatrix );
					castDir.Z 		= ClampF( castDir.Z, 0, 10 );
					targetPosition 	= position + ( 5 * castDir );
						
					parent.hand_aim_position = position;
					parent.hand_aim_direction = castDir;
						
					rotation.Roll = ClampF(rotation.Roll,-100, 0 );
					
					parent.templatename = "dlc\magicspellsrev\data\entities\great_swamp.w2ent";
					
					main_effect = (CEntity)theGame.CreateEntity( getQSSpawner().GreatSwampSpells.great_swamp, position, rotation );
					main_effect.PlayEffect('great_swamp_cone');
					main_effect.DestroyAfter(10);
			
					dummy_proj = (W3GreatSwampDummy)theGame.CreateEntity( getQSSpawner().GreatSwampSpells.great_swamp_dummy_projectile, position );
					dummy_proj.AddTag( 'spells_custom_projs' );
					dummy_proj.Init(thePlayer);
					dummy_proj.ShootProjectileAtPosition(0,	15, targetPosition, 10 );
					dummy_proj.DestroyAfter(10);
					
					Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
				}
				
				break;
			default:		
				break;
		}
	}
	
	private entry function cast_spells_axii_greatswamp_init()
	{
		if ( parent.spell_name == 'great_swamp_venom' )
		{
			vector_attach = Vector( -0.2, 0.07, 0.05 );
			
			effect_entity = (CEntity)theGame.CreateEntity( getQSSpawner().CommonSpells.great_swamp_effects, thePlayer.GetWorldPosition() ) ;
			effect_entity.CreateAttachment( thePlayer, 'l_weapon', vector_attach );
			effect_entity.PlayEffect( 'greatswamp_shot0' );
			effect_entity.StopEffect( 'greatswamp_shot0' );
			effect_entity.DestroyAfter(5);
			thePlayer.SoundEvent("monster_golem_dao_mv_foley_light");
		}
	}
	private function cast_spells_axii_swamp()
	{
		var venom						: W3GreatSwampVenom;
	
		if ( parent.spell_name == 'great_swamp_venom' )
		{
			if ( parent.actor && parent.actor.IsAlive() && spells_checkAttitude( parent.actor ) )
			{
				targetPosition = parent.actor.GetBoneWorldPosition( spells_get_pelvis_name( parent.actor ) );
				targetPosition.Z += 0.3;
			
				parent.templatename = "dlc\magicspellsrev\data\entities\great_swamp_venom_projectile.w2ent";

				venom = (W3GreatSwampVenom)theGame.CreateEntity( getQSSpawner().GreatSwampSpells.great_swamp_venom_projectile, thePlayer.GetWorldPosition() );
				venom.CreateAttachment( thePlayer, 'l_weapon', vector_attach );
				venom.AddTag( 'spells_custom_projs' );
				venom.AddTag( 'spells_from_sign' );
				venom.Init(thePlayer);
				venom.PlayEffect( 'venom' );
				venom.BreakAttachment();
				venom.ShootProjectileAtPosition(0, 25, targetPosition );
				venom.DestroyAfter(10);

				effect_entity = (CEntity)theGame.CreateEntity( getQSSpawner().CommonSpells.great_swamp_effects, thePlayer.GetWorldPosition() ) ;
				effect_entity.CreateAttachment( thePlayer, 'l_weapon', vector_attach );
				effect_entity.PlayEffect( 'greatswamp_shot' );
				effect_entity.DestroyAfter(3);
				
				Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
				
				thePlayer.SetCombatIdleStance( 1.f );
			}
		}
	}
	
	private entry function cast_spells_stream_swamp()
	{
		var damage_action_stream				: W3DamageAction;
		var victims 							: array<CActor>;
		var victim								: CActor;
		var damage 								: float;
		var i									: int;
		var castDir								: Vector;
		var targetPosition						: Vector;
		var position							: Vector;
		var slotMatrix 							: Matrix;
		var effectentity						: CEntity;
		var coll, normal 						: Vector;
		var lastpos 							: Vector;
		var entities							: array<CGameplayEntity>;
		var lastpos2 							: Vector;
	
		while ( true )
		{
			if ( has_stam_for_stream_spells() && thePlayer.GetBehaviorVariable	( 'IsCastingSign' ) == 1 )
			{
				thePlayer.CalcEntitySlotMatrix('l_weapon', slotMatrix);
				position = MatrixGetTranslation(slotMatrix);
				
				castDir 		= MatrixGetAxisX( thePlayer.GetBoneWorldMatrixByIndex( thePlayer.GetBoneIndex( 'l_weapon' ) ) );
				targetPosition  = position + ( 6 * castDir );
				
				parent.hand_aim_position = position;
				parent.hand_aim_direction = castDir;
			
				FindGameplayEntitiesInCone( entities, position, VecHeading( castDir ), 25, 6, 100 );
			
				victims = thePlayer.GetNPCsAndPlayersInCone( 6, VecHeading( castDir ), 25, 20, , FLAG_OnlyAliveActors);
				for (i=0; i<victims.Size(); i+=1)	
				{
					victim = (CActor)victims[i];
					if ( spells_checkAttitude( victim ) && victim.IsAlive() )
					{
						damage = get_damage_value_for_stream( victim, GetMagicVigil().get_magic_spellpower() );
						damage *= theTimer.timeDelta;
					
						damage_action_stream = new W3DamageAction in this;
						damage_action_stream.Initialize(thePlayer,victim,this,thePlayer.GetName()+"_sign",EHRT_None,CPS_SpellPower,false, false, true, false );
						damage_action_stream.SetProcessBuffsIfNoDamage(true);
						
						if ( ( (CNewNPC)victim ).IsShielded( thePlayer ) )
						{
							damage *= 0.5;
						
							if ( ( (CNewNPC)victim ).GetBehaviorVariable( 'bShieldUp' ) == 0.f )
							{
								( (CNewNPC)victim ).SetBehaviorVariable( 'bShieldUp', 1.f );
							}
							
							if ( ( (CNewNPC)victim ).GetStaminaPercents() > 0.1 )
							{
								( (CNewNPC)victim ).DrainStamina(ESAT_FixedValue, 3 );
							}
							else 
							{
								( (CNewNPC)victim ).ProcessShieldDestruction();
							}
						}
						else
						{
							//if( RandF()<0.3 ) 
							if ( parent.SpellsStreamEffectCalc( victim, theTimer.timeDelta, 0.6, 1 ) ) 
							{ 
								damage_action_stream.AddEffectInfo( EET_Poison, 2 ); 
							}
							//if( RandF()<0.1 )
							if ( parent.SpellsStreamEffectCalc( victim, theTimer.timeDelta, 0.6 ) ) 
							{ 
								damage_action_stream.AddEffectInfo( EET_SpellsSlowDownCritical, 1 ); 
							}
						}
						
						damage_action_stream.AddDamage(theGame.params.DAMAGE_NAME_FIRE, sp_fire_dmg_mod() * damage * 0.6 );
						damage_action_stream.AddDamage(theGame.params.DAMAGE_NAME_POISON, sp_pois_dmg_mod() * damage * 0.6 );
						damage_action_stream.AddEffectInfo( EET_SpellsSlowDownAverage, 1 );
						damage_action_stream.SetIsDoTDamage( theTimer.timeDelta );
							
						damage_action_stream.SetHitAnimationPlayType(EAHA_ForceNo);
						damage_action_stream.SetHitEffect('');
						damage_action_stream.SetHitEffect('', true );
						damage_action_stream.SetHitEffect('', false, true);
						damage_action_stream.SetHitEffect('', true, true);
					
						
						if ( spells_can_dismember( victim ) )
						{
							damage_action_stream.SetForceExplosionDismemberment();
						}
						
						theGame.damageMgr.ProcessAction( damage_action_stream );
						delete damage_action_stream;
					}
				}
				
				if( theGame.GetWorld().SweepTest( position + castDir, targetPosition, 0.3, coll, normal, parent.collisions_stream ) )
				{
					lastpos = coll;
					theGame.GetEntityByTag( 'spells_stream_collision' ).PlayEffectSingle('collision_fx');
				}
				else
				{
					theGame.GetEntityByTag( 'spells_stream_collision' ).StopAllEffects();
				}
				
				if ( !theGame.GetEntityByTag( 'spells_stream_collision' ) )
				{
					effectentity = theGame.CreateEntity( getQSSpawner().GreatSwampSpells.great_swamp_stream_collision, targetPosition, thePlayer.GetWorldRotation() );
					effectentity.AddTag('spells_stream_collision');
				}
				else
				{
					theGame.GetEntityByTag( 'spells_stream_collision' ).Teleport(lastpos);
				}
				
				Spells_drain_stamina_stream( parent.stamina_cost, parent.stamina_delay, theTimer.timeDelta );
			}
			else
			{
				thePlayer.SoundEvent("gui_no_stamina");
				parent.PushState('Vigil_Dreaming');
			}
			
			Sleep( theTimer.timeDelta );
		}
	
	}
	
	event OnLeaveState( nextStateName : name )
	{
	}
}


statemachine class SpellsGreatSwampPoisonSword extends CGameplayEntity 
{	
	var addSword			: SpellsGreatSwampPoisonSword;
	var attachedToBlades	: bool;
	var attachedToSPBlade	: bool;
	var euler_sword			: EulerAngles;
	
	function Spells_internalDestroySword()
	{
		//theGame.witcherLog.AddMessage("Spells_internalDestroySword");
		if ( HasTag('spells_blade_of_poison_first') )
		{
			SPGetPoisonBlade_2().Spells_internalDestroySword();
		}
		if ( HasTag('spells_blade_of_poison_second') )
		{
			BreakAttachment();
			Teleport( Vector( 0, 0, 0 ) );
		}
		
		//GotoState('SpellsMeteorFireSword_StateEmpty');
		RemoveTag('spells_blade_of_poison_first');
		RemoveTag('spells_blade_of_poison_second');
		RemoveTimers();
		StopAllEffects();
		DestroyAfter(3);
		
		//SoundEvent("fx_monster_nest_fire_small_stop");
	}

	event OnSpawned( spawnData : SEntitySpawnData )
	{
		if ( !theSound.SoundIsBankLoaded("ep2_mutations_02.bnk") )
		{
			theSound.SoundLoadBank( "ep2_mutations_02.bnk", true );
		}
		
		PlayEffectSingle('smoke');
		
		SPGetFlameOfDawn_1().Spells_internalDestroySword();
		SPGetFlameOfDawn_2().Spells_internalDestroySword();
		SPGetUlacileBlade_1().Spells_internalDestroySword();
		SPGetUlacileBlade_2().Spells_internalDestroySword();
		SPGetWinterBlade_1().Spells_internalDestroySword();
		SPGetWinterBlade_2().Spells_internalDestroySword();
		SPGetIceBlade_1().Spells_internalDestroySword();
		SPGetIceBlade_2().Spells_internalDestroySword();
		SPGetVampiricFlame_1().Spells_internalDestroySword();
		SPGetVampiricFlame_2().Spells_internalDestroySword();
		
		AddTimer('watcher', 0.01, true );
		AddTimer('play_effect', 0.2, true );
		
		//SoundEvent("fx_monster_nest_fire_small_start");
	}
	
	timer function play_effect(deltaTime : float, id : int) 
	{
		PlayEffectSingle('1');
		//PlayEffect('2');
		if ( GetMagicAddCombat().active && GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Spear' && HasTag('spells_blade_of_poison_first') )
		{
			PlayEffectSingle('1_1');
			//PlayEffect('2_2');
		}
		else
		{
			StopEffect('1_1');
		}
	}
	
	timer function watcher(deltaTime : float, id : int) 
	{
		if ( HasTag('spells_blade_of_poison_first') )
		{
			if ( GetMagicAddCombat().active && GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Blades' )
			{	
				if ( !attachedToBlades && !SPGetPoisonBlade_2() && !attachedToSPBlade )
				{
					attachedToBlades = true;
				
					addSword = (SpellsGreatSwampPoisonSword)theGame.CreateEntity( getQSSpawner().GreatSwampSpells.great_swamp_sword, thePlayer.GetWorldPosition() );
					addSword.CreateAttachment( GetMagicAddCombat().l_bladeA, 'trail', Vector( 0, 0, -0.6 ) );
					addSword.AddTag('spells_blade_of_poison_second');
					
					BreakAttachment();
					CreateAttachment( GetMagicAddCombat().r_blade, 'trail', Vector( 0, 0, -0.6 ) );
				}
			}
			else
			{	
				if ( attachedToBlades )
				{
					attachedToBlades = false;
					
					SPGetPoisonBlade_2().Spells_internalDestroySword();
					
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
			SPGetPoisonBlade_1().Spells_internalDestroySword();
			SPGetPoisonBlade_2().Spells_internalDestroySword();
		}
	}
}
function SPGetPoisonBlade_1() : SpellsGreatSwampPoisonSword
{
	var sword 			 : SpellsGreatSwampPoisonSword;
	
	sword = (SpellsGreatSwampPoisonSword)theGame.GetEntityByTag( 'spells_blade_of_poison_first' );
	return sword;
}
function SPGetPoisonBlade_2() : SpellsGreatSwampPoisonSword
{
	var sword 			 : SpellsGreatSwampPoisonSword;
	
	sword = (SpellsGreatSwampPoisonSword)theGame.GetEntityByTag( 'spells_blade_of_poison_second' );
	return sword;
}





