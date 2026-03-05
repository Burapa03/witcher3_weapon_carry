state PermafrostSpells in W3MagicVigil
{
	var damage_action			 						: W3DamageAction;
	var damage_value									: float;
	var actors 											: array<CActor>;
	var i												: int;
	var main_effect, effect_entity, permafrost_stream	: CEntity;
	var target											: CActor; 
	var entities 										: array<CGameplayEntity>; 
	var position 										: Vector;
	var rotation 										: EulerAngles;
	var slotMatrix 										: Matrix;
	var permafrost_trap   								: W3PermafrostTrap;
	var ents_destroy									: array< CEntity >;
	var duration										: float;
	var CustomEffect									: SCustomEffectParams;
	var castDir											: Vector;
	var targetPosition									: Vector;
	var icespear										: W3PermafrostSpear;
	var dummy											: CEntity;
	var dummy_proj                                      : W3PermafrostDummy;

	event OnEnterState( prevStateName : name )
	{
		if ( !theSound.SoundIsBankLoaded("magic_caranthil.bnk") )
		{
			theSound.SoundLoadBank( "magic_caranthil.bnk", false );
		}
		if ( !theSound.SoundIsBankLoaded("ep2_mutations_06.bnk") )
		{
			theSound.SoundLoadBank( "ep2_mutations_06.bnk", false );
		}
		if ( !theSound.SoundIsBankLoaded("magic_sorceress.bnk") )
		{
			theSound.SoundLoadBank( "magic_sorceress.bnk", false );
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
		
		if ( parent.spell_name == 'hybernation' )
		{
			hybernation_spell();
		}
	}
	
	event OnCastSpellAnimation( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
	{
		if ( animEventName == 'cast_begin' )
		{
		}
		else if ( animEventName == 'cast_throw' )
		{
			cast_spells_permafrost();
			thePlayer.RemoveCustomOrientationTarget( 'MagicSpells' );
		}
		else if ( animEventName == 'cast_end' )
		{
			cast_spells_axii_permafrost();
			parent.GotoState( 'Vigil_Dreaming' );
		}
	}
	
	private entry function hybernation_spell()
	{
		var sleep0			: float;
		var sleep1			: float;
		var pos 			: Vector;
		var rot 			: EulerAngles;
		var res 			: CEntityTemplate;
		var ents 			: array< CEntity >;
		var baseH			: float;
		var startTime		: float;
		var settA			: SAnimatedComponentSlotAnimationSettings;
		var idlePose		: name;
	
		if ( !theSound.SoundIsBankLoaded("monster_lessun.bnk") )
		{
			theSound.SoundLoadBank( "monster_lessun.bnk", true );
		}
		if ( !theSound.SoundIsBankLoaded("monster_wildhunt_minion.bnk") )
		{
			theSound.SoundLoadBank( "monster_wildhunt_minion.bnk", true );
		}
	
		res = getQSSpawner().PermafrostSpells.permafrost_ice_pillar_mesh;
	
		sleep0 = 1.5;
		sleep1 = 4;
		
		GetMagicVigil().set_is_in_custom_anim ( true );
		parent.can_interrupt = false;
		
		parent.sett.blendIn = 0.5f;
		parent.sett.blendOut = 0.5f;
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'utility_regeneration_edit', 'PLAYER_SLOT', parent.sett );
		
		Sleep( sleep0 / thePlayer.GetAnimationTimeMultiplier() );
		
		parent.LockEntryFunction(true);
		
		Spells_drain_stamina( parent.stamina_cost, sleep1, parent.signskill, true );
		
		set_player_invulnerable_hybernation_spell( true );
		
		rot = thePlayer.GetWorldRotation();
		rot.Yaw -= 180;
		pos = thePlayer.GetWorldPosition();
		pos.Z += 6;
		main_effect = (CEntity)theGame.CreateEntity( getQSSpawner().PermafrostSpells.permafrost_effects, pos, thePlayer.GetWorldRotation() );
		main_effect.PlayEffect('hybernation_start');
		main_effect.DestroyAfter(10);
		main_effect.SoundEvent("magic_ciri_appear");
		
		thePlayer.GetRootAnimatedComponent().FreezePoseFadeIn( 0.3 / thePlayer.GetAnimationTimeMultiplier() );
		thePlayer.EnablePathEngineAgent( false );
		
		Sleep( 0.3 );
		
		theGame.GetSurfacePostFX().AddSurfacePostFXGroup( TraceFloor( thePlayer.GetWorldPosition() ), 1.f, 5, 1.f, 10.f, 0);
		
		ents.Clear();
		for( i=0; i<=6; i+=1 )
		{
			rot.Yaw = RandRangeF(360,1);
			rot.Pitch = RandRangeF(45,-45);
			effect_entity = (CEntity)theGame.CreateEntity( res, thePlayer.GetWorldPosition(), rot );
			//effect_entity.PlayEffect('frozen');
			ents.PushBack( effect_entity );
		} 	
		thePlayer.SoundEvent("monster_wildhunt_minion_ice_spike_out");
		thePlayer.PlayEffect('spell_hybernation');
		
		//thePlayer.ForceSetStat( BCS_Vitality, 2000 );
		
		baseH = thePlayer.GetStatMax(BCS_Vitality) * 0.25;
		baseH += baseH * GetMagicVigil().spellpower_final * 0.5;
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + "Health = " + thePlayer.GetCurrentHealth() + "</font>"  );
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + "Heal for  = " + baseH + "</font>"  );
		startTime = EngineTimeToFloat( theGame.GetEngineTime() );
		while( ( EngineTimeToFloat( theGame.GetEngineTime() - startTime ) < sleep1 ) )
		{
			GetWitcherPlayer().GainStat( BCS_Vitality, baseH / sleep1 * theTimer.timeDelta );
			Sleep( theTimer.timeDelta );
		}
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + "Health NOW = " + thePlayer.GetCurrentHealth() + "</font>"  );
		
		
		main_effect.Teleport( thePlayer.GetWorldPosition() );
		main_effect.PlayEffect('hybernation_frags');
		
		entities.Clear();
		FindGameplayEntitiesInCylinder(entities, thePlayer.GetWorldPosition(), 3, 4, 100,, FLAG_OnlyAliveActors+FLAG_ExcludePlayer );
		if( entities.Size()>0 )
		{
			for( i = 0; i < entities.Size(); i += 1 )
			{
				entities[i].OnAardHit( NULL );
				target = (CActor)entities[i];
				if( target && spells_checkAttitude( target ) )									
				{
					damage_action =  new W3DamageAction in this;
					damage_action.Initialize( thePlayer, target, this, thePlayer.GetName()+"_sign", EHRT_None, CPS_Undefined, false, false, true, false);
					damage_action.SetProcessBuffsIfNoDamage(true);
					damage_action.SetHitEffect('');
					damage_action.SetHitEffect('', true );
					damage_action.SetHitEffect('', false, true);
					damage_action.SetHitEffect('', true, true);
				
					damage_action.AddEffectInfo( EET_Stagger );
					theGame.damageMgr.ProcessAction( damage_action );
					delete damage_action;
				}
			}
		}
		
		thePlayer.EnablePathEngineAgent( true );
		
		Sleep( 0.2 );
		
		for( i=0; i<=ents.Size(); i+=1 )
		{
			ents[i].Teleport( thePlayer.GetWorldPosition()+Vector(  0, 0, -100) );
			//ents[i].DestroyAllEffects();
			ents[i].DestroyAfter(0.5);
		} 	
		
		Sleep( 0.1 );

		thePlayer.DestroyEffect('spell_hybernation');
		thePlayer.GetRootAnimatedComponent().UnfreezePoseFadeOut( 0 );
		//thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT' );
		//////////////////////////
		if ( thePlayer.GetCombatIdleStance() == 0.f ) { idlePose = 'man_geralt_sword_alert_idle_left'; } else { idlePose = 'man_geralt_sword_alert_idle_right'; }
		
		settA.blendIn = 0.3;
		settA.blendOut = 1;
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( idlePose, 'PLAYER_SLOT', settA );
		
		Sleep( 0.05	/ thePlayer.GetAnimationTimeMultiplier() );
		
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', settA );
		////////////////////////////////////
		
		set_player_invulnerable_hybernation_spell( false );
		
		ents.Clear();
		
		parent.LockEntryFunction(false);
		parent.GotoState( 'Vigil_Dreaming' );
		
	}
	private function set_player_invulnerable_hybernation_spell( val : bool )
	{
		if ( val )
		{
			thePlayer.SetImmortalityMode( AIM_Invulnerable, AIC_Combat );
			thePlayer.SetCanPlayHitAnim(false);
			thePlayer.AddBuffImmunity_AllNegative('aurora_hybernation', true);
			
			thePlayer.RemoveBuff(EET_Bleeding,			true );
			thePlayer.RemoveBuff(EET_Burning, 			true );
			thePlayer.RemoveBuff(EET_Poison, 			true );
			thePlayer.RemoveBuff(EET_PoisonCritical,	true );
			thePlayer.RemoveBuff(EET_Swarm, 			true );
		}
		else
		{
			thePlayer.SetImmortalityMode( AIM_None, AIC_Combat );	
			thePlayer.SetCanPlayHitAnim(true);
			thePlayer.RemoveBuffImmunity_AllNegative('aurora_hybernation');
		}
	}
	
	private function cast_spells_permafrost()
	{
		switch( parent.spell_name )
		{
			case 'permafrost_trap':
				{
					theGame.GetEntitiesByTag('permafrost_trap_spells',ents_destroy);
					for( i=0; i<ents_destroy.Size(); i+=1 )
					{
						ents_destroy[i].AddTimer('destroy_permafrost_trap',0.0f);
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
					
					theGame.GetSurfacePostFX().AddSurfacePostFXGroup( TraceFloor( position ), 1.f, duration, 1.f, 10.f, 0);
						
					parent.templatename = "dlc\magicspellsrev\data\entities\permafrost_trap.w2ent";
						
					permafrost_trap = (W3PermafrostTrap)theGame.CreateEntity( getQSSpawner().PermafrostSpells.permafrost_trap, TraceFloor( position ), rotation );
					permafrost_trap.AddTimer('destroy_permafrost_trap', duration );
					permafrost_trap.AddTag('permafrost_trap_spells');
					permafrost_trap.AddTag( 'spells_from_sign' );
					
					Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
				}

				break;
			case 'permafrost_cone':
				{
					thePlayer.CalcEntitySlotMatrix('l_weapon', slotMatrix);
					position = MatrixGetTranslation(slotMatrix);
					rotation = MatrixGetRotation(slotMatrix);
						
					castDir 		= MatrixGetAxisX( slotMatrix );
					castDir.Z 		= ClampF( castDir.Z, 0, 10 );
					targetPosition 	= position + ( 5 * castDir );
						
					parent.hand_aim_position = position;
					parent.hand_aim_direction = castDir;
						
					rotation.Roll = ClampF(rotation.Roll,-100,10);
					
					parent.templatename = "dlc\magicspellsrev\data\entities\permafrost.w2ent";
					
					main_effect = (CEntity)theGame.CreateEntity( getQSSpawner().PermafrostSpells.permafrost, position, rotation );
					main_effect.PlayEffect('permafrost_cone');
					main_effect.DestroyAfter(10);
			
					dummy_proj = (W3PermafrostDummy)theGame.CreateEntity( getQSSpawner().PermafrostSpells.permafrost_dummy_projectile, position );
					dummy_proj.AddTag( 'spells_custom_projs' );
					dummy_proj.Init(thePlayer);
					dummy_proj.ShootProjectileAtPosition(0,	15, targetPosition, 10 );
					dummy_proj.DestroyAfter(10);
					
					Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
				}
				
				break;
			case 'permafrost_stream':
				{
					parent.templatename = "dlc\magicspellsrev\data\entities\permafrost.w2ent";
					
					permafrost_stream = (CEntity)theGame.CreateEntity( getQSSpawner().PermafrostSpells.permafrost, thePlayer.GetWorldPosition() );
					//main_effect.PlayEffect('permafrost_stream_act');
					permafrost_stream.CreateAttachment( thePlayer, 'l_weapon');
					permafrost_stream.AddTag('spells_alt_stream');
					
					parent.stamina_cost = CalculateAttributeValue( GetWitcherPlayer().GetSkillAttributeValue( parent.signskill, 'stamina_cost_per_sec', false, true ) * 0.5 );
					parent.stamina_cost += parent.stamina_cost * get_stamina_cost_mult_streams(); 
					
					parent.stamina_delay = CalculateAttributeValue( GetWitcherPlayer().GetSkillAttributeValue( parent.signskill, 'stamina_delay', false, true ) );
					parent.stamina_delay += parent.stamina_delay * get_stamina_delay_mult(); 
					
					register_cancel_input_spells();
					
					parent.stream_hits.Clear();
					
					cast_spells_stream_permafrost();
				}

				break;
			default:		
				break;
		}
	}
	
	private function cast_spells_axii_permafrost()
	{
		var vector_attach : Vector;
	
		if ( parent.spell_name == 'permafrost_spear' )
		{
			if ( parent.actor && parent.actor.IsAlive() && spells_checkAttitude( parent.actor ) )
			{
				targetPosition = parent.actor.GetBoneWorldPosition( spells_get_pelvis_name( parent.actor ) );
				targetPosition.Z += 0.3;
			
				parent.templatename = "dlc\magicspellsrev\data\entities\permafrost_icespear.w2ent";

				vector_attach = Vector( -0.2, 0.07, 0.05 );

				icespear = (W3PermafrostSpear)theGame.CreateEntity( getQSSpawner().PermafrostSpells.permafrost_icespear, thePlayer.GetWorldPosition() );
				icespear.CreateAttachment( thePlayer, 'l_weapon', vector_attach );
				icespear.AddTag( 'spells_custom_projs' );
				icespear.AddTag( 'spells_from_sign' );
				icespear.Init(thePlayer);
				icespear.PlayEffect( 'fire_fx' );
				icespear.PlayEffect( 'fire_fx2' );
				icespear.BreakAttachment();
				icespear.ShootProjectileAtPosition(0, 25, targetPosition );
				icespear.DestroyAfter(10);

				effect_entity = (CEntity)theGame.CreateEntity( getQSSpawner().PermafrostSpells.permafrost_effects, thePlayer.GetWorldPosition() ) ;
				effect_entity.CreateAttachment( thePlayer, 'l_weapon', vector_attach );
				effect_entity.PlayEffect( 'permafrost_shot' );
				effect_entity.DestroyAfter(3);
				
				Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
				
				thePlayer.SetCombatIdleStance( 1.f );
			}
		}
	}
	
	private entry function cast_spells_stream_permafrost()
	{
		var damage_action_stream				: W3DamageAction;
		var victims 							: array<CActor>;
		var victimburn, victim					: CActor;
		var damage 								: float;
		var channelDmg 							: SAbilityAttributeValue;
		var i									: int;
		var castDir								: Vector;
		var targetPosition						: Vector;
		var position							: Vector;
		var slotMatrix 							: Matrix;
		var effectentity, effectsound, ground	: CEntity;
		var coll, normal 						: Vector;
		var lastpos 							: Vector;
		var lastpos2 							: Vector;
		var entities							: array<CGameplayEntity>;
		var	timestamp							: float;
		var colls								: array< name >;
		var Burn								: SCustomEffectParams;
		var results 							: array<SRaycastHitResult>;
		var res, effect_expl					: CEntity;
		var ind 								: int;
		var min 								: float;
		var can_burn							: bool;
		
		if ( !theSound.SoundIsBankLoaded("magic_eredin.bnk") )
		{
			theSound.SoundLoadBank( "magic_eredin.bnk", false );
		}
		if ( !theSound.SoundIsBankLoaded("monster_golem_ice.bnk") )
		{
			theSound.SoundLoadBank( "monster_golem_ice.bnk", false );
		}
		
		colls.Clear();
		colls.PushBack( 'Terrain' );
		
		GetMagicEffectLeft().PlayEffect('ma_winter_heavy');
		
		effectentity = theGame.CreateEntity( getQSSpawner().PermafrostSpells.permafrost_stream_collision, targetPosition, thePlayer.GetWorldRotation() );
		effectentity.AddTag('spells_stream_collision');
		
		effectsound = theGame.CreateEntity( getQSSpawner().CommonSpells.dummy_light_ent, targetPosition, thePlayer.GetWorldRotation() );
		effectsound.SoundEvent("magic_caranthil_vfx_icemeteor_firefx_loop_start");
		//effectsound.SoundEvent("magic_caranthil_vfx_icespear_firefx_loop_start");
		effectsound.AddTag('spells_stream_collision_sound2');
		
		GetMagicEffectLeft().SoundEvent("magic_eredin_meteorite_marker_loop_start");
		GetMagicEffectLeft().SoundEvent("magic_eredin_meteorite_marker_loop_start");
		GetMagicEffectLeft().SoundEvent("monster_golem_ice_vfx_trail_loop_start");
		GetMagicEffectLeft().SoundEvent("monster_golem_ice_vfx_trail_loop_start");
		
		/*
		magic_caranthil	
			magic_caranthil_vfx_icemeteor_firefx_loop_start crack
			magic_caranthil_vfx_icespear_firefx_loop_start
			
		magic_eredin
			magic_eredin_meteorite_marker_loop_start !!
		
		monster_golem_ice
			monster_golem_ice_vfx_trail_loop_start
		*/
		
		can_burn = false;
		
		while ( true )
		{
			if ( has_stam_for_stream_spells() && thePlayer.GetBehaviorVariable	( 'IsCastingSign' ) == 1 )
			{
				thePlayer.CalcEntitySlotMatrix('l_weapon', slotMatrix);
				position = MatrixGetTranslation(slotMatrix);
				
				castDir 		= MatrixGetAxisX( thePlayer.GetBoneWorldMatrixByIndex( thePlayer.GetBoneIndex( 'l_weapon' ) ) );
				targetPosition  = position + ( 40 * castDir );
				
				parent.hand_aim_position = position;
				parent.hand_aim_direction = castDir;
				
				results.Clear();
				FindActorsAtLine( position, targetPosition, 0.1f, results );
				
				if ( results.Size() > 0 )
				{
					min = results[0].distance;
					ind = 0;
					for( i=1; i<results.Size(); i+=1 )
					{
						if(results[i].distance < min)
						{
							min = results[i].distance;
							ind = i;
						}
					}
				}
				
				if(results[ind].component)
				{
					res = results[ind].component.GetEntity();
					
					if ( !parent.stream_hits.Contains( ((CGameplayEntity) res) ) && !((CGameplayEntity) res).HasTag('spells_custom_projs') )
					{
						((CGameplayEntity) res).OnAardHit( NULL );
						parent.stream_hits.PushBack( ((CGameplayEntity) res) );
					}
					
					victim = (CActor)res;
			
					if ( spells_checkAttitude( victim ) && victim.IsAlive() )
					{
						damage = get_damage_value_for_stream( victim, GetMagicVigil().get_magic_spellpower() );
						damage *= theTimer.timeDelta;
					
						damage_action_stream = new W3DamageAction in this;
						damage_action_stream.Initialize(thePlayer,victim,this,thePlayer.GetName()+"_sign",EHRT_None,CPS_SpellPower,false, false, true, false );
						damage_action_stream.SetProcessBuffsIfNoDamage(true);
						
						//if ( ( (CNewNPC)victim ).IsShielded( thePlayer ) )
						//{
							//damage *= 0.5;
						
							//if ( ( (CNewNPC)victim ).GetBehaviorVariable( 'bShieldUp' ) == 0.f )
							//{
							//	( (CNewNPC)victim ).SetBehaviorVariable( 'bShieldUp', 1.f );
							//}
							
							//if ( ( (CNewNPC)victim ).GetStaminaPercents() > 0.05 )
							//{
								damage_action_stream.AddEffectInfo( EET_SlowdownFrost, 3 );
								//( (CNewNPC)victim ).DrainStamina(ESAT_FixedValue, 3 );
							//}
							//else 
							//{
								if ( parent.SpellsStreamEffectCalc( victim, theTimer.timeDelta, 0.6 ) ) 
								{ 
									damage_action_stream.AddEffectInfo( EET_Frozen, 1 );
								}
							//}
						//}
						//else
						//{
						//	damage_action_stream.AddEffectInfo( EET_Burning, 1 ); 
						//}
						
						damage_action_stream.AddDamage(theGame.params.DAMAGE_NAME_FROST, sp_frost_dmg_mod() * damage );
						damage_action_stream.SetIsDoTDamage( theTimer.timeDelta );
						damage_action_stream.SetHitAnimationPlayType(EAHA_Default);
						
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
				
				if( theGame.GetWorld().SweepTest( position + castDir, targetPosition, 0.1, coll, normal, parent.collisions_stream ) )
				{
					lastpos = coll;
					theGame.GetEntityByTag( 'spells_stream_collision' ).PlayEffectSingle('collision_fx');
					theGame.GetEntityByTag( 'spells_stream_collision' ).PlayEffectSingle('collision_fx1');
					theGame.GetEntityByTag( 'spells_stream_collision' ).Teleport(lastpos);
					theGame.GetEntityByTag( 'spells_stream_collision_sound2' ).Teleport(lastpos);
					
					if ( VecDistance( lastpos2, coll ) > 0.2 )
					{
						lastpos2 = coll;
						theGame.GetSurfacePostFX().AddSurfacePostFXGroup( lastpos2, 0.3f, 8.0f, 1.0f, 6.0f, 0 );
					}
					
				}
				else
				{
					theGame.GetEntityByTag( 'spells_stream_collision' ).StopAllEffects();
					//theGame.GetEntityByTag( 'spells_stream_collision' ).Teleport(targetPosition);
					theGame.GetEntityByTag( 'spells_stream_collision_sound2' ).Teleport(targetPosition);
				}
				
				if ( ( EngineTimeToFloat( theGame.GetEngineTime() ) - timestamp ) > 0.15 )
				{
					timestamp = EngineTimeToFloat( theGame.GetEngineTime() );
					permafrost_stream.PlayEffect('permafrost_stream_act', theGame.GetEntityByTag( 'spells_stream_collision_sound2' ) );
					//permafrost_stream.PlayEffect('permafrost_stream_act', theGame.GetEntityByTag( 'spells_stream_collision_sound2' ) );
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