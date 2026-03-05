state EyeOfTheStorm in W3MagicVigil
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
		if ( !theSound.SoundIsBankLoaded("magic_yennefer.bnk") )
		{
			theSound.SoundLoadBank( "magic_yennefer.bnk", false );
		}
		if ( !theSound.SoundIsBankLoaded("magic_eredin.bnk") )
		{
			theSound.SoundLoadBank( "magic_eredin.bnk", false );
		}
		if ( !theSound.SoundIsBankLoaded("monster_dettlaff_vampire.bnk") )
		{
			theSound.SoundLoadBank( "monster_dettlaff_vampire.bnk", false );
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
		
		if ( parent.spell_name == 'zeitgeist' )
		{
			zeitgeist_spell_start();
		}
		else
		if ( parent.spell_name == 'ephemeral_blades' )
		{
			ephemeral_blades_spell();
		}
	}
	
	event OnCastSpellAnimation( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
	{
		if ( animEventName == 'cast_begin' )
		{
		}
		else if ( animEventName == 'cast_throw' )
		{
			cast_spells_stormeye();
		}
		else if ( animEventName == 'cast_end' )
		{
			parent.GotoState( 'Vigil_Dreaming' );
		}
	}
	
	private entry function ephemeral_blades_spell()
	{
		var chain					: AssassinChain;
		var bowCheck				: bool;
	
		bowCheck = false;
	
		if ( parent.spell_name == 'ephemeral_blades' && is_holding_sword_spells(true) )
		{
			GetMagicVigil().set_is_in_custom_anim ( true );
		
			if ( !thePlayer.IsInCombat() )
			{
				animAndEffectEye();
				
				Sleep( 0.7 / thePlayer.GetAnimationTimeMultiplier() );
				
				thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', parent.sett );
				
				if ( GetMagicAddCombat().GetCurrentStateName() != 'Magic_AdditionalCombat_Blades' )
				{
					GetAssassinChain().Destroy();
					
					if ( SPGetSpiritualBlade() )
					{
						SPGetSpiritualBlade().toDestroy();
					}
					if ( GetArdatBow() )
					{
						GetArdatBow().OnArdatCancelForce();
					}
					
					GetMagicAddCombat().GotoState( 'Magic_AdditionalCombat_Blades' );
				}
				else
				{
					GetMagicAddCombat().GotoState( 'Magic_AdditionalCombat_WaitingState' );
				}
			}
			else
			{
				if ( GetMagicAddCombat().GetCurrentStateName() != 'Magic_AdditionalCombat_Blades' )
				{
					GetAssassinChain().Destroy();
					
					if ( GetArdatBow() )
					{
						bowCheck = true;
						GetArdatBow().OnArdatCancel();
					}
					
					if ( SPGetSpiritualBlade() )
					{
						animAndEffectEye();
						
						Sleep( 0.7 / thePlayer.GetAnimationTimeMultiplier() );
					
						SPGetSpiritualBlade().toDestroy();
						
						//thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', parent.sett );
					}
					else if ( bowCheck )
					{
						while( thePlayer.GetBehaviorGraphInstanceName() != 'Gameplay' && bowCheck )
						{
							Sleep(0.001);
						}
						bowCheck = false;
						
						animAndEffectEye();
						
						Sleep( 0.7 / thePlayer.GetAnimationTimeMultiplier() );
						
						thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', parent.sett );
					}
					else
					{
						animAndEffectEye();
						
						Sleep( 0.7 / thePlayer.GetAnimationTimeMultiplier() );
						
						thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', parent.sett );
					}
					
					GetMagicAddCombat().GotoState( 'Magic_AdditionalCombat_Blades' );
				}
				else
				{
					animAndEffectEye();
					
					Sleep( 0.7 / thePlayer.GetAnimationTimeMultiplier() );
					
					thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', parent.sett );
					
					GetMagicAddCombat().GotoState( 'Magic_AdditionalCombat_WaitingState' );
				}
			}
			
			//Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
		}
		
		parent.GotoState( 'Vigil_Dreaming' );
	}
	function animAndEffectEye()
	{
		parent.sett.blendIn = 0.5f;
		parent.sett.blendOut = 0.5f;
	
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'utility_taunt_from_dodge_addC', 'PLAYER_SLOT', parent.sett );
		thePlayer.SoundEvent("cmb_weapon_swoosh_heavy_slow");
	}
	
	private entry function zeitgeist_spell_start()
	{
		var movementAdjustor		: CMovementAdjustor;
		var ticket 				: SMovementAdjustmentRequestTicket;
		var pos					: Vector;
		var dummy					: CEntity;
		var hitTargets				: array<CGameplayEntity>;
		var disable_force_dis		: bool;
		var wound 					: name;
		var temp 					: CR4Player;
		var weaponEntity			: CItemEntity;
		var newPos					: Vector;
		var camerastat				: CStaticCamera;
		var attAction 				: W3Action_Attack;
		
		var speed, duraion, sleep0, sleep1, rot, dist : float;
		
		parent.LockEntryFunction(true);
		
		
		speed = 60;
		duraion = 0.4;
		sleep0 = 0.4;
		sleep1 = 0.4;
		
		parent.zeitgeist_dest = Vector( 0, 0, 0);
	
		if ( parent.actor && parent.actor.IsAlive() 
			&& spells_checkAttitude( parent.actor ) 
			&& parent.actor.GetDistanceFromGround( 1.5 ) < 1.f 
			&& thePlayer.IsEnemyVisible( parent.actor )
			&& parent.actor.GetGameplayVisibility()
			)
		{
			weaponEntity = thePlayer.inv.GetItemEntityUnsafe( thePlayer.inv.GetItemFromSlot('r_weapon') );
			weaponEntity.PlayEffect('light_trail_extended_fx');
			
			create_eye_of_the_storm_body_trails_slash( false );
			create_eye_of_the_storm_body_trails_slash( true );
			thePlayer.PlayEffect('him_smoke_slash');
			
			thePlayer.SetImmortalityMode( AIM_Invulnerable, AIC_Combat );
			thePlayer.SetCanPlayHitAnim(false);
			thePlayer.AddBuffImmunity_AllNegative('god_spells_slash_storm', true);
			
			thePlayer.GotoState('camera_slash_state');
			
			GetMagicVigil().set_is_in_custom_anim ( true );
			register_cancel_input_spells();
			parent.can_interrupt = false;
			parent.sett.blendIn = 0.3f;
			parent.sett.blendOut = 0.5f;
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_geralt_sword_attack_fast_back_1_rp_40ms_spells', 'PLAYER_SLOT', parent.sett );
			
			movementAdjustor = thePlayer.GetMovingAgentComponent().GetMovementAdjustor();
			movementAdjustor.CancelAll();
			
			ticket = movementAdjustor.CreateNewRequest( 'Spells_rotation_zeitgeist');
			movementAdjustor.AdjustmentDuration( ticket, sleep0 / thePlayer.GetAnimationTimeMultiplier() );
			movementAdjustor.Continuous( ticket );
			movementAdjustor.KeepActiveFor( ticket, sleep0 / thePlayer.GetAnimationTimeMultiplier() );
			movementAdjustor.RotateTowards( ticket, parent.actor );
			
			Sleep ( sleep0 / thePlayer.GetAnimationTimeMultiplier() );
			
			thePlayer.SoundEvent("monster_dettlaff_vampire_movement_whoosh_med");
			thePlayer.SoundEvent("monster_dettlaff_vampire_movement_whoosh_med");
			
			weaponEntity.PlayEffect('light_trail_extended_fx');
			
			thePlayer.EnableCharacterCollisions(false);
		
			pos = parent.actor.PredictWorldPosition(0.35) + VecFromHeading( AngleNormalize180( thePlayer.GetHeading() - NodeToNodeAngleDistance( parent.actor, thePlayer ) ) ) * 2;
			if( !theGame.GetWorld().NavigationFindSafeSpot( pos, 0.3, 0.3 , newPos ) )
			{
				theGame.GetWorld().NavigationFindSafeSpot( pos, 0.3, 3 , newPos );
				pos = newPos;
			}
			
			parent.zeitgeist_dest = pos;
			
			dist = VecDistance( thePlayer.GetWorldPosition(), pos );
			
			FindGameplayEntitiesInCone( hitTargets, thePlayer.GetWorldPosition(), VecHeading( thePlayer.GetWorldForward() ),10,dist,999,,FLAG_ExcludePlayer+FLAG_OnlyAliveActors);
			
			ticket = movementAdjustor.CreateNewRequest( 'spells_slide_to_zeitgeist' );
			movementAdjustor.AdjustmentDuration( ticket, sleep1 / thePlayer.GetAnimationTimeMultiplier() );
			movementAdjustor.SlideTo(ticket, pos);
			movementAdjustor.RotateTowards( ticket, parent.actor );
			
			rotation = thePlayer.GetInventory().GetItemEntityUnsafe(thePlayer.GetInventory().GetCurrentlyHeldSword()).GetWorldRotation();
			
			Sleep ( sleep1 / thePlayer.GetAnimationTimeMultiplier() );
			
			thePlayer.DestroyEffect('him_smoke_slash');
			
				//damage_value = get_swords_damage( GetMagicVigil().get_magic_spellpower() );
			
				for ( i = 0; i <= hitTargets.Size(); i+=1 )
				{
					hitTargets[i].AddAbility( 'DisableFinishers', true );
					thePlayer.AddAbility( 'ForceDismemberment' );
				
					attAction = new W3Action_Attack in theGame.damageMgr;
					attAction.Init( (CGameplayEntity)thePlayer, hitTargets[i], thePlayer, thePlayer.GetInventory().GetItemFromSlot( 'r_weapon' ), 
					theGame.params.ATTACK_NAME_HEAVY, thePlayer.GetName(), EHRT_Heavy, false, false, theGame.params.ATTACK_NAME_HEAVY, AST_Jab, ASD_DownUp, true, false, false, false,,,,,);
				
					attAction.SetSoundAttackType( 'wpn_stab' );
					attAction.SetCriticalHit();
				
					theGame.damageMgr.ProcessAction( attAction );	
					
					delete attAction;
				
					hitTargets[i].RemoveAbility( 'DisableFinishers' );
					thePlayer.RemoveAbility( 'ForceDismemberment' );
				
				}
				
				Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
			
			if ( !theGame.IsDialogOrCutscenePlaying() )
			{
				thePlayer.GotoState('Combat');
			}
			else
			{
				thePlayer.PopState();
			}
			
			parent.can_interrupt = true;
			
			thePlayer.EnableCharacterCollisions(true);
			thePlayer.SetImmortalityMode( AIM_None, AIC_Combat );	
			thePlayer.SetCanPlayHitAnim(true);
			thePlayer.RemoveBuffImmunity_AllNegative('god_spells_slash_storm');
			
			parent.LockEntryFunction(false);
			Sleep ( 1 / thePlayer.GetAnimationTimeMultiplier() );
				
		}
		parent.LockEntryFunction(false);
		parent.GotoState( 'Vigil_Dreaming' );
	}
	
	
	private function create_eye_of_the_storm_body_trails_slash( start : bool )	
	{
		var bonenames			: array< name >;

		bonenames.Clear();
		bonenames.PushBack( 'head' );	
		bonenames.PushBack( 'l_foot' );	
		bonenames.PushBack( 'r_foot' );	
		bonenames.PushBack( 'r_bicep2' );	
		bonenames.PushBack( 'l_bicep2' );	
		bonenames.PushBack( 'r_forearm' );	
		bonenames.PushBack( 'l_forearm' );	
		bonenames.PushBack( 'r_kneeRoll' );	
		bonenames.PushBack( 'l_kneeRoll' );	
		bonenames.PushBack( 'pelvis' );	
		bonenames.PushBack( 'torso3' );	
		
		for( i = 0; i < bonenames.Size(); i += 1 )
		{
			effect_entity = SpellsCreateFXEntityAtBoneTemp( getQSSpawner().EyeOfTheStorm.storm_eye, bonenames[i], true, thePlayer );
			effect_entity.PlayEffect('trails2');
			if ( start )
			{
				effect_entity.PlayEffect('trails2');
				effect_entity.BreakAttachment();
				effect_entity.StopAllEffectsAfter(2);
				effect_entity.DestroyAfter(8);
			}
			else
			{
			
				effect_entity.StopAllEffectsAfter(1);
				effect_entity.DestroyAfter(5);
			}
		}
	}
	
	private function cast_spells_stormeye()
	{
		switch( parent.spell_name )
		{
			case 'storm_slow':
				{
					duration = 5;
					duration += duration * ( GetMagicVigil().get_magic_spellpower() * 0.5 );
					
					//theGame.witcherLog.AddMessage("DURATION  =  " + duration);
				
					CustomEffect.effectType = EET_EyeOfTheStorm;
					CustomEffect.creator = GetWitcherPlayer();
					CustomEffect.duration = duration;
					GetWitcherPlayer().AddEffectCustom( CustomEffect );
					
					Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
					
					thePlayer.SoundEvent("magic_yennefer_q310_spell_01");
					
					theGame.GetEntityByTag('storm_eye_effect').PlayEffect('storm_eye');
					theGame.GetEntityByTag('storm_eye_effect').StopEffect('storm_eye');
				}

				break;
			case 'dead_time':
				{
					duration = 3;
					duration += duration * ( GetMagicVigil().get_magic_spellpower() * 0.5 );
					
					//theGame.witcherLog.AddMessage("DURATION  =  " + duration);
				
					position = thePlayer.GetWorldPosition() + thePlayer.GetWorldForward();
					position = TraceFloor( position );
				
					parent.templatename = "dlc\magicspellsrev\data\entities\eye_of_the_storm_deadtime.w2ent";
					main_effect = (CEntity)theGame.CreateEntity( getQSSpawner().EyeOfTheStorm.eye_of_the_storm_deadtime, position, thePlayer.GetWorldRotation() );
					main_effect.PlayEffect( 'blast_lv3' );
					main_effect.DestroyAfter(10);
				
					actors = thePlayer.GetNPCsAndPlayersInRange( 10, 100, , FLAG_OnlyAliveActors);
					for (i=0; i<actors.Size(); i+=1)	
					{
						if ( spells_checkAttitude( actors[i] ) )
						{
							CustomEffect.effectType = EET_SpellsSlowDownCritical;
							CustomEffect.creator = GetWitcherPlayer();
							CustomEffect.duration = duration;
							actors[i].AddEffectCustom( CustomEffect );
						}
					}
					
					thePlayer.SoundEvent("magic_eredin_geralt_fight_fadeout");
					
					Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
				}
				break;
			default:		
				break;
		}
	}
	
	event OnLeaveState( nextStateName : name )
	{
	}
}


statemachine class StormEyeSpell extends CGameplayEntity
{
	event OnSpawned( spawnData : SEntitySpawnData )
	{
		GotoState('Eye_of_the_storm_state');
		
		//thePlayer.AddAnimEventChildCallback(this,	'SlowMo',							'OnAnimEvent_SlowMo_spells');
	}
	
	event OnDestroyed()
	{
	}
}

state Eye_of_the_storm_state in StormEyeSpell
{	
	var i					: int;
	var speed				: float;
	var actor				: CActor;
	var actors				: array<CActor>;
	var slowdown 			: float;
	var storm_slowdown		: array<int>;

	event OnEnterState( prevStateName : name )
	{
		slowdown = 0.7 - ( GetMagicVigil().get_magic_spellpower() * 0.1 );
		slowdown = ClampF( slowdown, 0.3, 0.7 );	
		//theGame.witcherLog.AddMessage("SPELL POWER: " + ( GetMagicVigil().get_magic_spellpower() * 0.1 ) );
		//theGame.witcherLog.AddMessage("SLOWDOWN: " + slowdown );
		//slowdown = 0.1;
		//theGame.SetTimeScale(slowdown, theGame.GetTimescaleSource(ETS_TutorialFight), theGame.GetTimescalePriority(ETS_TutorialFight) );
		theGame.SetTimeScale(slowdown, theGame.GetTimescaleSource(ETS_DebugInput), theGame.GetTimescalePriority(ETS_DebugInput) );
		
		if ( storm_slowdown.Size() == 0 )
		{
			speed = 1 / slowdown;
			storm_slowdown.PushBack( thePlayer.SetAnimationSpeedMultiplier( 1 / slowdown ) );
			//theGame.witcherLog.AddMessage("PLAYER SPEED: " + ( 1 / slowdown ) );
			//theGame.witcherLog.AddMessage("PLAYER SPEED OLD: " + ( 2 - slowdown ) );
			
			GetMagicVigil().set_other_speed_mult( speed );
		}
		
		Eye_of_the_storm_state_checking();
		
		actors.Clear();
	}
	
	private entry function Eye_of_the_storm_state_checking()
	{
		while(true)
		{
			actor = ((CActor) thePlayer.GetDisplayTarget());
			if ( !actor.HasAbility('DisableFinishers') )
			{
				actor.AddAbility( 'DisableFinishers', false );
				actors.PushBack(actor);
			}
			
			if ( theGame.GetTimeScale() != slowdown && !GetMagicVigil().tel_spell_active && !thePlayer.HasBuff( EET_Blizzard ) )
			{
				theGame.SetTimeScale( slowdown, theGame.GetTimescaleSource(ETS_DebugInput), theGame.GetTimescalePriority(ETS_DebugInput) );	
			}
			
			if ( storm_slowdown.Size() == 0 && !GetMagicVigil().tel_spell_active && !thePlayer.HasBuff( EET_Blizzard ) )
			{
				speed = 1 / slowdown;
				storm_slowdown.PushBack( thePlayer.SetAnimationSpeedMultiplier( 1 / slowdown ) );
				//theGame.witcherLog.AddMessage("PLAYER SPEED: " + ( 1 / slowdown ) );
				//theGame.witcherLog.AddMessage("PLAYER SPEED OLD: " + ( 2 - slowdown ) );
				
				GetMagicVigil().set_other_speed_mult( speed );
			}
			
			if ( GetMagicVigil().tel_spell_active || thePlayer.HasBuff( EET_Blizzard ) )
			{
				if ( storm_slowdown.Size() != 0 )
				{
					for( i=0; i<storm_slowdown.Size(); i+=1 )
					{
						thePlayer.ResetAnimationSpeedMultiplier( storm_slowdown[i] );
					}
					storm_slowdown.Clear();
					GetMagicVigil().set_other_speed_mult( 0 );
				}
				
				if ( thePlayer.HasBuff( EET_Blizzard ) )
				{
					theGame.RemoveTimeScale( theGame.GetTimescaleSource(ETS_DebugInput) );
				}
				
			}	
			
			if ( storm_slowdown.Size() != 0 && GetMagicVigil().other_speed_mult == 0 )
			{
				GetMagicVigil().set_other_speed_mult( speed );
			}
			
			Sleep( 0.01 / thePlayer.GetAnimationTimeMultiplier() );
		}
	}
	
	event OnLeaveState( nextStateName : name )
	{
		//if ( !GetMagicVigil().tel_spell_active )
		//{
			theGame.RemoveTimeScale( theGame.GetTimescaleSource(ETS_DebugInput) );
		//}
		
		for( i=0; i<storm_slowdown.Size(); i+=1 )
		{
			thePlayer.ResetAnimationSpeedMultiplier( storm_slowdown[i] );
		}
		storm_slowdown.Clear();
		GetMagicVigil().set_other_speed_mult( 0 );
		
		for( i=0; i<actors.Size(); i+=1 )
		{
			actors[i].RemoveAbility('DisableFinishers');
		}
	}
}






state camera_slash_state in CR4Player extends ExtendedMovable 
{
	var was_in_combat			: bool;
	var camera 					: CCustomCamera;
	var init_pos				: Vector;

	event OnEnterState( prevStateName : name )
	{
		init_pos = thePlayer.GetWorldPosition();
		thePlayer.EnableManualCameraControl( false, 'spells_slash' );
		//theGame.witcherLog.AddMessage("camera_slash_state " );
		super.OnEnterState(prevStateName);
	}
	
	event OnGameCameraTick( out moveData : SCameraMovementData, dt : float )
	{	
		camera = (CCustomCamera)theCamera.GetTopmostCameraObject();
		camera.SetAllowAutoRotation( true );
		UpdateCameraInteriorSlash( moveData, dt );
		return true;
			//super.OnGameCameraTick( moveData, dt );
	}
	
	event OnGameCameraPostTick( out moveData : SCameraMovementData, dt : float )
	{
			//moveData.pivotRotationController.SetDesiredHeading( moveData.pivotRotationValue.Yaw );
			//moveData.pivotRotationController.SetDesiredPitch( moveData.pivotRotationValue.Pitch );
		
			//parent.OnGameCameraPostTick( moveData, dt );
		UpdateCameraInteriorSlash( moveData, dt );
		return true;
			//super.OnGameCameraPostTick( moveData, dt );
	}
	
	event OnLeaveState( nextStateName : name )
	{
		thePlayer.EnableManualCameraControl( true, 'spells_slash' );
		super.OnLeaveState(nextStateName);
	}
	
	protected function UpdateCameraInteriorSlash( out moveData : SCameraMovementData, timeDelta : float )
	{
		var destYaw : float;
		var targetPos : Vector;
		var playerToTargetVector : Vector;
		var playerToTargetAngles : EulerAngles;
		var playerToTargetPitch : float;
		var _tempVelocity : float;
		var playerChestPosition, displayTargetChestPosition : Vector;
		var boneIdx : int = -1;
		var actorDispTarget : CActor;
		
		theGame.GetGameCamera().ChangePivotRotationController( 'CombatInterior' );
		theGame.GetGameCamera().ChangePivotDistanceController( 'Default' );
		theGame.GetGameCamera().ChangePivotPositionController( 'Default' );		
		
		moveData.pivotRotationController = theGame.GetGameCamera().GetActivePivotRotationController();
		moveData.pivotDistanceController = theGame.GetGameCamera().GetActivePivotDistanceController();
		moveData.pivotPositionController = theGame.GetGameCamera().GetActivePivotPositionController();
		
		DampFloatSpring(interiorCameraDesiredPositionMult, _tempVelocity, 10.f, 0.7f, timeDelta);
		
		moveData.pivotPositionController.SetDesiredPosition( parent.GetWorldPosition(), interiorCameraDesiredPositionMult); 
		moveData.pivotDistanceController.SetDesiredDistance( 3.5f );
			
				/*
				if ( GetMagicVigil().actor )
				{
					playerToTargetVector = GetMagicVigil().actor.GetWorldPosition() - parent.GetWorldPosition();
					moveData.pivotRotationController.SetDesiredHeading( VecHeading( playerToTargetVector ), 0.5f );
				}
				else
					moveData.pivotRotationController.SetDesiredHeading( moveData.pivotRotationValue.Yaw, 0.5f );
				*/
				
		if ( GetMagicVigil().zeitgeist_dest == Vector( 0, 0, 0) )
		{
			playerToTargetVector = thePlayer.GetHeadingVector();
			moveData.pivotRotationController.SetDesiredHeading( VecHeading( playerToTargetVector ) - 180, 0.7f );
		}
		else
		{
			playerToTargetVector = GetMagicVigil().zeitgeist_dest - init_pos;
			moveData.pivotRotationController.SetDesiredHeading( VecHeading( playerToTargetVector ) - 180, 1.5f );
		}
		
		
		if ( AbsF( playerToTargetVector.Z ) <= 1.f )
		{
			if ( parent.IsGuarded() )
				moveData.pivotRotationController.SetDesiredPitch( -25.f );
			else
				moveData.pivotRotationController.SetDesiredPitch( -15.f );
		}
		else
		{
			playerToTargetAngles = VecToRotation( playerToTargetVector );
			playerToTargetPitch = playerToTargetAngles.Pitch + 10;
			
			
			
			moveData.pivotRotationController.SetDesiredPitch( playerToTargetPitch * -1, 0.5f );
		}
	
		moveData.pivotPositionController.offsetZ = 1.55f;
		DampVectorSpring( moveData.cameraLocalSpaceOffset, moveData.cameraLocalSpaceOffsetVel, Vector( 0.f, -3.f, 0.f ), 1.f, timeDelta );
	}	
}


