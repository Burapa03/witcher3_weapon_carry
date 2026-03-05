
exec function spbloodsmokefree()
{
	if ( FactsQuerySum("spells_blood_smoke_free_fly") <=0 )
	{
		FactsAdd( "spells_blood_smoke_free_fly",, -1 );
	}
	else
	{
		FactsRemove( "spells_blood_smoke_free_fly");
	}
}
	
function GetBloodForm() : BloodMoonForm
{
	var form 			 : BloodMoonForm;
	
	form = (BloodMoonForm)theGame.GetEntityByTag( 'blood_moon_smoke' );
	return form;
}

statemachine class BloodMoonForm extends CGameplayEntity
{
	var active 						: bool;
	var camerastat						: CStaticCamera;
	var actionBlockingExceptions		: array<EInputActionBlock>;
	var saveLockId						: int;

	function getstatcampr( out stpos : Vector, out strot : EulerAngles )
	{
		stpos = camerastat.GetWorldPosition();
		strot = camerastat.GetWorldRotation();
	}

	event OnSpawned( spawnData : SEntitySpawnData )
	{
		theGame.GetEntityByTag( 'blood_moon_smoke_old' ).Destroy();
		
		FactsAdd("spellsBloodMoonFormActive",, -1 );
		theGame.CreateNoSaveLock( "BloodMoonForm", saveLockId, false, false );
	
		actionBlockingExceptions.PushBack( EIAB_ExplorationFocus );
		actionBlockingExceptions.PushBack( EIAB_OpenMap );
		
		theGame.GetBehTreeReactionManager().CreateReactionEventIfPossible( thePlayer, 'CastSignAction', 5.f, 8.0f, 1.f, 999, true );
		
		active = true;
		
		thePlayer.BlockAllActions( 'MagicSpellsSmoke', true, actionBlockingExceptions );
		thePlayer.SetTemporaryAttitudeGroup('neutral_to_player',3);
		thePlayer.SetImmortalityMode( AIM_Invulnerable, AIC_Default );
		clear_guarding_buffs_spells( false );
		thePlayer.AddBuffImmunity_AllCritical( 'bloodmoon_form_spells', true );
		thePlayer.AddBuffImmunity_AllNegative( 'bloodmoon_form_spells', true );
		
		GotoState('BloodMoonForm_State');
	
	}
	
	function stop_existence()
	{
		//thePlayer.GotoState('Combat');
		SoundEvent("monster_dettlaff_monster_combat_construct_dash_vfx");
		SoundEvent("magic_yennefer_necromancy_loop_stop");
	
		active = false;
	
		RemoveTag('blood_moon_smoke');
		AddTag('blood_moon_smoke_old');
	
		RemoveTimer('existence');
		
		theGame.GetGameCamera().Activate( 0.6 );
		
		camerastat.DestroyAfter(2);
		
		//StopAllEffects();
		DestroyAfter(5);
		
		AddTimer( 'visibility', 0.3 );
		
		thePlayer.UnblockAction( EIAB_Sprint, 'MagicSpellsSmoke' );
		thePlayer.UnblockAction( EIAB_RunAndSprint, 'MagicSpellsSmoke' );
	}
}

state BloodMoonForm_State in BloodMoonForm
{
	var mult_val					: float;
	var smooth						: float;
	var start						: float;
	var eff						: CEntity;
	var ascend, descend			: name;
	var mouse_mult, joy_mult		: float;
	var last_context				: name;

	var effTemp		: CEntityTemplate;
	var camTemp		: CEntityTemplate;

	event OnEnterState( prevStateName : name )
	{
		BloodMoonForm_Process();
	}
	
	latent function loadStuff()
	{
		var timeInit					: float;
		
		timeInit = EngineTimeToFloat( theGame.GetEngineTime() );
	
		if ( !theSound.SoundIsBankLoaded("monster_dettlaff_monster.bnk") )
		{
			theSound.SoundLoadBank( "monster_dettlaff_monster.bnk", false );
		}
		if ( !theSound.SoundIsBankLoaded("magic_yennefer.bnk") )
		{
			theSound.SoundLoadBank( "magic_yennefer.bnk", false );
		}
		
		while( !theSound.SoundIsBankLoaded("monster_dettlaff_monster.bnk") || !theSound.SoundIsBankLoaded("magic_yennefer.bnk") )
		{
			Sleep( 0.01 );
		}
		
		effTemp = getQSSpawner().BloodMoonSpells.bloodmoon_effects;
		camTemp = getQSSpawner().BloodMoonSpells.camera_cust;
		
		//theGame.witcherLog.AddMessage("stuff loaded" + ":  " + ( EngineTimeToFloat( theGame.GetEngineTime() ) - timeInit ) );
	}
	entry function BloodMoonForm_Process()
	{
		loadStuff();
		
		parent.SoundEvent("monster_dettlaff_monster_combat_construct_dash_vfx");
		parent.SoundEvent("magic_yennefer_necromancy_loop_start");
		parent.SoundEvent("magic_yennefer_necromancy_loop_start");
		
		ascend	= 'Jump';
		descend = 'SwordSheathe';
		
		mouse_mult = 0.3;
		joy_mult = 0.3;
		
		smooth = 0.1;
		mult_val = 0.1;
		
		eff = GetMagicVigil().CreateFXEntityAtBoneSpellsGl( effTemp, 'pelvis', true );
		eff.PlayEffect('bats2');
		eff.DestroyAfter(5);
		
		parent.camerastat = (CStaticCamera)theGame.CreateEntity( camTemp, theCamera.GetCameraPosition(), theCamera.GetCameraRotation() );
		parent.camerastat.deactivationDuration = 0.5;
		parent.camerastat.activationDuration = 0.5;
		parent.camerastat.fadeStartDuration = 0.5;
		parent.camerastat.fadeEndDuration = 0.5;
		parent.camerastat.AddTag('stat_cam_smoke_spell');
		parent.camerastat.Run();
		
		thePlayer.RemoveBuff( EET_Abysswatcher );
		thePlayer.RemoveBuff( EET_EyeOfTheStorm );
		thePlayer.RemoveBuff( EET_Invisibilityspell );
		thePlayer.RemoveBuff( EET_WeakeningAura );
		
		thePlayer.RemoveBuff(EET_AirDrainDive);
		thePlayer.RemoveBuff(EET_Drowning);
		thePlayer.ResumeEffects(EET_AutoAirRegen,'Diving');
		thePlayer.RemoveBuff(EET_StaminaDrainSwimming);
		
		thePlayer.SetVisibility(false);
		
		if ( FactsQuerySum("spells_blood_smoke_free_fly") <=0 )
		{
			parent.PlayEffect('bats2');
			parent.PlayEffect('bats3');
		}
		
		parent.AddTimer( 'existence', 0.00001f, true );
		
		start = theGame.GetEngineTimeAsSeconds();
		
		theInput.RegisterListener( this, 'OnCastSpell', 				'CastMagicSpell' );
		theInput.RegisterListener( this, 'OnCastSpellsHold', 			'CastMagicSpellHold' );
	}
	
	event OnCastSpell( action : SInputAction )
	{
		if ( ( theGame.GetEngineTimeAsSeconds() - start ) > 1 )
		{
			if ( parent.active )
			{
				parent.stop_existence();
			}
		}
	}
	event OnCastSpellsHold( action : SInputAction )
	{
	}
	
	timer function rehide ( deltaTime : float , id : int )
	{
		thePlayer.SetVisibility(true);
		thePlayer.SetVisibility(false);
	}
	
	timer function existence ( deltaTime : float , id : int )
	{
		var vec 			: Vector;
		var rot 			: EulerAngles;
		var cam 			: CStaticCamera;
		var crot			: EulerAngles;
		var cpos			: Vector;
		var ent 			: CEntity;
		var pos				: Vector;
		var velocity 		: Vector;
		var cpos0			: Vector;
		var finalpos		: Vector;
		var safespot		: Vector;
		var testpos			: Vector;
		var posmult 		: float;
		var _tempVelocity   : float;
		
		
		mult_val = 0.2;
		smooth = 0.15;
		
		if ( //thePlayer.IsSwimming() || 
			theGame.IsDialogOrCutscenePlaying() 
			|| thePlayer.IsInNonGameplayCutscene()
			//|| thePlayer.IsInGameplayScene()
			|| theGame.IsCurrentlyPlayingNonGameplayScene()
			//|| theGame.IsFading()
			//|| theGame.IsBlackscreen() 
			) 
		{	
			parent.stop_existence();
			return;
		}
		
		if ( theInput.IsActionPressed('Sprint') )
		{
			mult_val += 0.5;
			smooth = 0.1;
		}
		
		crot = parent.camerastat.GetWorldRotation();
		if ( thePlayer.IsPCModeEnabled() )
		{
			if ( theGame.IsInvertCameraX() )
			{
				crot.Yaw += theInput.GetActionValue( 'GI_MouseDampX' ) * mouse_mult;
			}
			else
			{
				crot.Yaw -= theInput.GetActionValue( 'GI_MouseDampX' ) * mouse_mult;
			}
			
			if ( theGame.IsInvertCameraY() )
			{
				crot.Pitch += theInput.GetActionValue( 'GI_MouseDampY' ) * mouse_mult;
			}
			else
			{
				crot.Pitch -= theInput.GetActionValue( 'GI_MouseDampY' ) * mouse_mult;
			}
			
		}
		else
		{
			if ( theGame.IsInvertCameraX() )
			{
				crot.Yaw += theInput.GetActionValue( 'GI_AxisRightX' ) * joy_mult;
			}
			else
			{
				crot.Yaw -= theInput.GetActionValue( 'GI_AxisRightX' ) * joy_mult;
			}
			
			if ( theGame.IsInvertCameraY() )
			{
				crot.Pitch -= theInput.GetActionValue( 'GI_AxisRightY' ) * joy_mult;
			}
			else
			{
				crot.Pitch += theInput.GetActionValue( 'GI_AxisRightY' ) * joy_mult;
			}
		}
		
		crot.Pitch = ClampF( crot.Pitch, -60, 60);
		
		rot = parent.GetWorldRotation();
		rot.Yaw = crot.Yaw;
		//this.TeleportWithRotation( this.GetWorldPosition(), rot );
		
		pos = parent.GetWorldPosition();
		
		if ( thePlayer.IsEffectActive('dripping_water') )
		{
			thePlayer.DestroyEffect('dripping_water');
		}
		
		if ( theInput.GetContext() != last_context )
		{
			parent.AddTimer('rehide', 0.5 );
		}
		last_context = theInput.GetContext();
		
		if ( theInput.GetContext() == 'JumpClimb' )
		{
			theInput.SetContext('Diving');
		}
		
		if ( theInput.IsActionPressed( 'RadialMenu' ) )
		{
			if ( crot.Pitch > 10 )
			{
				pos.Z += 0.75 * mult_val;
			}
			if ( crot.Pitch < -20 )
			{
				pos.Z -= 0.75 * mult_val;
			}
			pos.Z = test_z( pos );
		}
		
		if ( theInput.GetActionValue('GI_AxisLeftY') !=0 
			|| theInput.GetActionValue('GI_AxisLeftX') !=0 
			|| theInput.IsActionPressed( descend )
			|| theInput.IsActionPressed( ascend )
			|| theInput.IsActionPressed( 'DiveDown' )
			|| theInput.IsActionPressed( 'DiveUp' )
			|| theInput.IsActionPressed( 'Finish' )
			|| theInput.IsActionPressed( 'ExplorationInteraction' )
			)
		{
			if ( theInput.IsActionPressed( ascend ) || theInput.IsActionPressed( 'DiveUp' ) || theInput.IsActionPressed( 'ExplorationInteraction' ) )
			{
				pos.Z += 
				0.75
				* mult_val;
			}
			if ( theInput.IsActionPressed( descend ) || theInput.IsActionPressed( 'DiveDown' ) || theInput.IsActionPressed( 'Finish' ) )
			{
				pos.Z -= 
				0.75
				* mult_val;
			}
			
			if ( FactsQuerySum("spells_blood_smoke_free_fly") <=0 )
			{
				pos.Z = test_z( pos );
			}
			
			finalpos = pos;
			
			if ( theInput.GetActionValue('GI_AxisLeftY') !=0 || theInput.GetActionValue('GI_AxisLeftX') !=0 )
			{
				vec.X += theInput.GetActionValue( 'GI_AxisLeftX' );
				vec.Y += theInput.GetActionValue( 'GI_AxisLeftY' );
				
				testpos = pos + VecFromHeading( AngleNormalize( VecHeading(vec) + parent.GetHeading() ) ) * mult_val;
				//if ( theGame.GetWorld().NavigationClearLineInDirection( pos, testpos, 0.3, safespot ) )
				
				if ( FactsQuerySum("spells_blood_smoke_free_fly") >0 )
				{
					finalpos = testpos;
				}
				else
				if ( TestLineOfSight_spells( testpos ) )
				{
					finalpos = testpos;
				}
			}
			
			parent.TeleportWithRotation( finalpos, rot );
		}
		else
		{
			parent.TeleportWithRotation( pos, rot );
		}
		
		/*
		if ( theInput.IsActionPressed('Sprint') && ( theInput.GetActionValue('GI_AxisLeftY') !=0 || theInput.GetActionValue('GI_AxisLeftX') !=0 ) )
		{
			parent.PlayEffectSingle('screff');
		}
		else
		{
			parent.StopEffect('screff');
		}
		*/
		/*
		if ( theInput.IsActionPressed( 'CastSign' ) )
		{
			
			theGame.GetGuiManager().ShowNotification( (string)
			theGame.GetWorld().NavigationFindSafeSpot( this.GetWorldPosition(), 1, 2, safespot )
			);
			
			//theGame.GetGuiManager().ShowNotification( crot.Pitch );
		
		}
		*/
		posmult = 4;
		//DampFloatSpring( posmult, _tempVelocity, 4.f, 0.2f, deltaTime);
		cpos = parent.GetWorldPosition() - parent.GetWorldForward() * posmult;
		cpos.Z += 3;
		cpos0 = parent.camerastat.GetWorldPosition();
		DampVectorSpring( cpos0, velocity, cpos, smooth, deltaTime );
		parent.camerastat.TeleportWithRotation( cpos0, crot );
		
		thePlayer.TeleportWithRotation( parent.GetWorldPosition(), parent.GetWorldRotation() );
	}
	
	function test_z( pos : Vector ) : float
	{
		var water		: float;
		var ret			: float;
		var Z			: float;
		var outPosition, outNormal, tempPosition1, tempPosition2 : Vector;
		
		ret = pos.Z;
		
		tempPosition1 = pos;
		tempPosition1.Z -= 128;
		
		tempPosition2 = pos;
		tempPosition2.Z += 1;
		
		if ( thePlayer.IsInWaterTrigger() )
		{
			theGame.GetWorld().NavigationComputeZ( pos, pos.Z - 128, pos.Z + 1, Z );
			if( Z > pos.Z)
			{
				ret = Z;
			} 
		}
		else
		{
			theGame.GetWorld().StaticTrace( tempPosition2, tempPosition1, outPosition, outNormal );
			if( outPosition.Z > pos.Z)
			{
				ret = outPosition.Z;
			}
		}
		
		/*
		water = theGame.GetWorld().GetWaterLevel( pos, true );
		water += 1;
		if ( water > pos.Z )
		{
			ret = water;
		}
		*/
		
		return ret;
	}
	
	timer function visibility ( deltaTime : float , id : int )
	{
		parent.DestroyAllEffects();
		
		parent.BreakAttachment();
		parent.CreateAttachment( thePlayer, 'quen_sphere' );
		parent.BreakAttachment();
		parent.PlayEffect('bats1');
		
		parent.AddTimer( 'assume_control', 0.3 );
	}
	timer function assume_control ( deltaTime : float , id : int )
	{
		FactsRemove("spellsBloodMoonFormActive");
		theGame.ReleaseNoSaveLock( parent.saveLockId );
	
		thePlayer.SetVisibility(true);
		
		thePlayer.BlockAllActions( 'MagicSpellsSmoke', false );
		thePlayer.ResetTemporaryAttitudeGroup(3);
		thePlayer.SetImmortalityMode( AIM_None, AIC_Default );
		thePlayer.RemoveBuffImmunity_AllNegative('bloodmoon_form_spells');
		thePlayer.RemoveBuffImmunity_AllCritical('bloodmoon_form_spells');
		
		theInput.RegisterListener( GetMagicVigil(), 'OnCastSpell', 				'CastMagicSpell' );
		theInput.RegisterListener( GetMagicVigil(), 'OnCastSpellsHold', 			'CastMagicSpellHold' );
		
		theGame.GetBehTreeReactionManager().CreateReactionEventIfPossible( thePlayer, 'CastSignAction', 5.f, 8.0f, 1.f, 999, true );
		
		if ( thePlayer.IsSwimming() )
		{
			thePlayer.StartAirRegen();
			thePlayer.PauseEffects(EET_AutoAirRegen,'Diving',true);
			thePlayer.AddEffectDefault(EET_AirDrainDive, NULL, 'Diving');
			thePlayer.AddEffectDefault(EET_StaminaDrainSwimming, NULL, 'Swimming');
		}
		else if ( !theGame.IsDialogOrCutscenePlaying() && !thePlayer.IsInNonGameplayCutscene() && !theGame.IsCurrentlyPlayingNonGameplayScene() )
		{
			thePlayer.GotoState('Combat');
		}
	}
	
	event OnDestroyed()
	{
		FactsRemove("spellsBloodMoonFormActive");
		theGame.ReleaseNoSaveLock( parent.saveLockId );
	}
}

state BloodMoonSpells in W3MagicVigil
{
	var damage_action			 						: W3DamageAction;
	var damage_value									: float;
	var actors 											: array<CActor>;
	var i												: int;
	var main_effect, effect_entity, quileg_stream		: CEntity;
	var target											: CActor; 
	var entities 										: array<CGameplayEntity>; 
	var position 										: Vector;
	var rotation 										: EulerAngles;
	var slotMatrix 										: Matrix;
	var ents_destroy									: array< CEntity >;
	var duration										: float;
	var CustomEffect,CustomEffect2						: SCustomEffectParams;
	var castDir											: Vector;
	var targetPosition									: Vector;
	var bloodmoon_form									: BloodMoonForm;

	event OnEnterState( prevStateName : name )
	{
		if ( !theSound.SoundIsBankLoaded("monster_dettlaff_monster.bnk") )
		{
			theSound.SoundLoadBank( "monster_dettlaff_monster.bnk", false );
		}
		if ( !theSound.SoundIsBankLoaded("magic_yennefer.bnk") )
		{
			theSound.SoundLoadBank( "magic_yennefer.bnk", false );
		}
		
		if ( parent.spell_name == 'blood_moon_trap' )
		{
			if ( parent.actor && parent.actor.IsAlive() )
			{
				thePlayer.SetSlideTarget( parent.actor );
				parent.AddTimer('rotate_towards_target', 0.0001, true );
			}
		}
		else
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
		
		cast_spells_valerie_devour();
		
		if ( parent.spell_name == 'pure_existence' && thePlayer.IsInCombat() )
		{
			pure_form_spell_start();
		}
		
		if ( parent.spell_name == 'vampiric_flame' )
		{
			vampiric_flame_spell();
		}
	}
	
	private entry function vampiric_flame_spell()
	{
		var vampiricFlame					: SpellsVampiricFlameSword;
	
		if ( parent.spell_name == 'vampiric_flame' && is_holding_sword_spells() )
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
			
			if ( !SPGetVampiricFlame_1() )
			{
				GetAssassinChain().Destroy();
				thePlayer.RemoveBuff( EET_LukatielSword );
				
				vampiricFlame = (SpellsVampiricFlameSword)theGame.CreateEntity( getQSSpawner().BloodMoonSpells.blood_moon_sword, thePlayer.GetWorldPosition() );
				vampiricFlame.CreateAttachment( thePlayer, 'r_weapon' );
				vampiricFlame.AddTag('spells_vampiricflame_sword');
				vampiricFlame.AddTag('spells_vampiricflame_sword_first');
			}
			else
			{
				SPGetVampiricFlame_1().Spells_internalDestroySword();
				SPGetVampiricFlame_2().Spells_internalDestroySword();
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
		if ( animEventName == 'cast_throw' )
		{
			cast_spells_bloodmoon();
		}
		if ( animEventName == 'cast_end' )
		{
			cast_spells_blood_moon_trap();
			cast_spells_valerie_devour_act();
			if ( parent.spell_name != 'pure_existence' )
			{
				parent.GotoState( 'Vigil_Dreaming' );
			}
		}
	}
	
	private function cast_spells_bloodmoon()
	{
		var basePos, pos			: Vector;
		var rot 					: EulerAngles;
		var spikeEnt				: CEntity;
		var PositionLocal			: Vector;
		var PositionGlobal			: Vector;
		var polarAngle, unitAngle 	: float;
		var radius, angle		 	: float;
		
		switch( parent.spell_name )
		{
			case 'blood_cone':
				{
					thePlayer.CalcEntitySlotMatrix('l_weapon', slotMatrix);
					position = MatrixGetTranslation(slotMatrix);
					rotation = thePlayer.GetWorldRotation();
				
					castDir 		= MatrixGetAxisX( slotMatrix );
					castDir.Z 		= ClampF( castDir.Z, 0, 10 );
					targetPosition 	= position + ( 5 * castDir );
						
					parent.hand_aim_position = position;
					parent.hand_aim_direction = castDir;
						
					//rotation.Yaw += 90;
					
					parent.templatename = "dlc\magicspellsrev\data\entities\blood_moon_cone.w2ent";
					
					main_effect = (CEntity)theGame.CreateEntity( getQSSpawner().BloodMoonSpells.blood_moon_cone, position, rotation );
					main_effect.PlayEffect('cone_lv3');
					main_effect.DestroyAfter(10);
					
					parent.templatename = "dlc\magicspellsrev\data\entities\blood_moon_cone2.w2ent";
					
					effect_entity = (CEntity)theGame.CreateEntity( getQSSpawner().BloodMoonSpells.blood_moon_cone2, position, rotation );
					effect_entity.PlayEffect('cone'); 
					effect_entity.StopAllEffectsAfter(0.5);
					effect_entity.DestroyAfter(10);
					
					actors = thePlayer.GetNPCsAndPlayersInCone( 9, VecHeading( castDir ), 60, 100, , FLAG_OnlyAliveActors);
					for (i=0; i<actors.Size(); i+=1)	
					{
						if ( spells_checkAttitude( actors[i] ) )
						{
							CustomEffect.effectType = EET_BloodLeash;
							CustomEffect.creator = thePlayer;
							CustomEffect.sourceName = thePlayer.GetName();
							CustomEffect.duration = GetMagicVigil().get_magic_spellpower() * 5;
							actors[i].AddEffectCustom(CustomEffect);
							
							CustomEffect2.effectType = EET_Bleeding;
							CustomEffect2.creator = thePlayer;
							CustomEffect2.sourceName = thePlayer.GetName();
							CustomEffect2.duration = RandRangeF(4.0, 0.9);;
							actors[i].AddEffectCustom(CustomEffect2);
						}
						//theGame.witcherLog.AddMessage("duration " + (string)( GetMagicVigil().get_magic_spellpower() * 5 ) );
					}
				
					thePlayer.SoundEvent("magic_yennefer_q310_spell_03");
					thePlayer.SoundEvent("monster_dettlaff_monster_movement_whoosh_large");
		
					Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
					
					parent.GotoState( 'Vigil_Dreaming' );
				}
				
				break;
			case 'valerie_stream':
				{
					parent.stamina_cost = CalculateAttributeValue( GetWitcherPlayer().GetSkillAttributeValue( parent.signskill, 'stamina_cost_per_sec', false, true ) * 0.5 );
					parent.stamina_cost += parent.stamina_cost * get_stamina_cost_mult_streams(); 
					
					parent.stamina_delay = CalculateAttributeValue( GetWitcherPlayer().GetSkillAttributeValue( parent.signskill, 'stamina_delay', false, true ) );
					parent.stamina_delay += parent.stamina_delay * get_stamina_delay_mult(); 
					
					register_cancel_input_spells();
					
					cast_spells_stream_valerie();
				}
				
				break;
			case 'pure_existence':
				{
					if ( !thePlayer.IsInCombat() )
					{
						parent.templatename = "dlc\magicspellsrev\data\entities\blood_moon_form.w2ent";
						bloodmoon_form = (BloodMoonForm)theGame.CreateEntity( getQSSpawner().BloodMoonSpells.blood_moon_form, thePlayer.GetWorldPosition(), thePlayer.GetWorldRotation());
						bloodmoon_form.AddTag('blood_moon_smoke');
						
						Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
						
						parent.GotoState( 'Vigil_Dreaming' );
					}
				}
				
				break;
			default:		
				break;
		}
	}
	
	
	private function cast_spells_blood_moon_trap()
	{
		var vortex 	: W3BloodVortex;
	
		if ( parent.spell_name == 'blood_moon_trap' )
		{
			theGame.GetEntitiesByTag('blood_vortex_spells',ents_destroy);
			for( i=0; i<ents_destroy.Size(); i+=1 )
			{
				ents_destroy[i].AddTimer('destroy_blood_vortex',0.0f);
			} 	
			
			parent.templatename = "dlc\magicspellsrev\data\entities\blood_moon_trap.w2ent";
		
			duration = 10;
			duration += duration * ( GetMagicVigil().get_magic_spellpower() * 0.5 );
		
			position = thePlayer.GetWorldPosition() + thePlayer.GetWorldForward()*6;
		
			position = find_position_spells( position );
		
			vortex = (W3BloodVortex)theGame.CreateEntity( getQSSpawner().BloodMoonSpells.blood_moon_trap, TraceFloor( position ), thePlayer.GetWorldRotation());
			vortex.AddTimer('destroy_blood_vortex', duration );
			vortex.AddTag('blood_vortex_spells');
			vortex.AddTag( 'spells_from_sign' );
			
			Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
		}
	}
	
	private function cast_spells_valerie_devour()
	{
		if ( parent.spell_name == 'valerie_devour' )
		{
			if ( parent.actor && parent.actor.IsAlive() && spells_checkAttitude( parent.actor ) 
				&& VecDistance(thePlayer.GetWorldPosition(), parent.actor.GetWorldPosition()) <= 5 )
			{
				GetMagicEffectLeft().PlayEffect('ma_valerie_');
				GetMagicEffectLeft().PlayEffect('ma_valerie_');
			
			}
			else
			{
				thePlayer.SetBehaviorVariable( 'bStopSign', 1.f );
				thePlayer.SetBehaviorVariable( 'axiiResisted', 1.f );
				
				parent.GotoState( 'Vigil_Dreaming' );
			}
		}
	}
	
	private function cast_spells_valerie_devour_act()
	{
		if ( parent.spell_name == 'valerie_devour' )
		{
			effect_entity = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().BloodMoonSpells.bloodmoon_effects, true, parent.actor );
			effect_entity.PlayEffect('devour_drain', GetMagicEffectLeft() );
			effect_entity.StopAllEffects();
			effect_entity.PlayEffect('devour_hit');
			effect_entity.DestroyAfter(5.0);
			
			effect_entity = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.runeword_4, true, parent.actor );
			effect_entity.DestroyAfter(5.0);
			
			duration = MaxF( 3, MinF( 8, GetMagicVigil().get_magic_spellpower() * 4 ) );
			//theGame.witcherLog.AddMessage("DURAION  =  " + duration );
			
			damage_value = MaxF( parent.actor.GetMaxHealth()*0.10, parent.actor.GetMaxHealth() * GetMagicVigil().get_magic_spellpower() * 0.05 );
			damage_value = ClampF ( damage_value, parent.actor.GetMaxHealth()*0.05, parent.actor.GetMaxHealth()*0.20 );
			damage_value += damage_value * get_overall_mult();
			if ( theGame.GetInGameConfigWrapper().GetVarValue('magic_spells', 'spells_rand_dmg') )
			{
				damage_value *= RandRangeF(1.1, 0.9);
			}
			
			damage_action = new W3DamageAction in this;
			damage_action.Initialize(thePlayer,parent.actor,this,thePlayer.GetName()+"_sign",EHRT_None,CPS_Undefined,false, false, true, false );
			damage_action.SetProcessBuffsIfNoDamage(true);
			damage_action.AddDamage( theGame.params.DAMAGE_NAME_DIRECT, sp_direct_dmg_mod() * damage_value );
			//damage_action.AddEffectInfo( EET_SpellsSlowDownAverage, duration ); 
			damage_action.AddEffectInfo( EET_Stagger ); 
			
			parent.drinkhealth( ClampF ( damage_value, 0, GetWitcherPlayer().GetMaxHealth()*0.1 ) );
			
			if ( spells_can_dismember( parent.actor ) )
			{
				damage_action.SetForceExplosionDismemberment();
			}
			
			theGame.damageMgr.ProcessAction( damage_action );
			delete damage_action;
		
			if( !parent.actor.IsAlive() )
			{
				if ( !parent.actor.UsesEssence() )
				{
					effect_entity = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.blood_explode, true, parent.actor );
					effect_entity.PlayEffect('blood_explode');
					effect_entity.DestroyAfter(5.0);
				}
			}
		
			Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
		}
	}
		
	private entry function cast_spells_stream_valerie()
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
		var effectentity, effect, ground		: CEntity;
		var coll, normal						: Vector;
		var lastpos 							: Vector;
		var lastpos2 							: Vector;
		var entities							: array<CGameplayEntity>;
		var	timestamp							: float;
		var colls								: array< name >;
		var customeffect						: SCustomEffectParams;
		var results 							: array<SRaycastHitResult>;
		var res, effect_expl					: CEntity;
		var ind 								: int;
		var min 								: float;
		var can_burn							: bool;
		var tscale								: float;
		
		tscale = theGame.GetTimeScale();
		
		thePlayer.playerAiming.StartAiming( spells_em_bolt() );
		
		effectentity = theGame.CreateEntity( getQSSpawner().BloodMoonSpells.bloodmoon_effects, thePlayer.playerAiming.GetThrowPosition(), thePlayer.GetWorldRotation() );
		effectentity.AddTag('spells_stream_collision');
		
		GetMagicEffectLeft().PlayEffect('ma_valerie_');GetMagicEffectLeft().PlayEffect('ma_valerie_');
		//GetMagicEffectLeft().PlayEffect('ma_valerie_1');
		
		GetMagicEffectLeft().SoundEvent("monster_dettlaff_monster_combat_trap_trapped_LP");
		
		/*
		GetMagicEffectLeft().SoundEvent("sign_axii_target_guard_loop_end");
		GetMagicEffectLeft().SoundEvent("sign_axii_target_guard_loop_end");
		GetMagicEffectLeft().SoundEvent("sign_axii_target_guard_loop_end");
		GetMagicEffectLeft().SoundEvent("magic_yennefer_necromancy_loop_start");
		GetMagicEffectLeft().SoundEvent("magic_yennefer_necromancy_loop_start");
		GetMagicEffectLeft().SoundEvent("magic_yennefer_necromancy_loop_start");
		*/
		
		while ( true )
		{
			if ( has_stam_for_stream_spells() && thePlayer.GetBehaviorVariable	( 'IsCastingSign' ) == 1 )
			{	
				/*
				if ( tscale != theGame.GetTimeScale() )
				{
					thePlayer.playerAiming.RemoveAimingSloMo();
				}
				*/
				
				thePlayer.CalcEntitySlotMatrix('l_weapon', slotMatrix);
				position = MatrixGetTranslation(slotMatrix);
				
				castDir 		= MatrixGetAxisX( thePlayer.GetBoneWorldMatrixByIndex( thePlayer.GetBoneIndex( 'l_weapon' ) ) );
				targetPosition  = position + ( 40 * castDir );
				
				parent.hand_aim_position = position;
				parent.hand_aim_direction = castDir;
				
				results.Clear();
				FindActorsAtLine( position, thePlayer.playerAiming.GetThrowPosition(), 0.3f, results );
				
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
					
					victim = (CActor)res;
			
					if ( spells_checkAttitude( victim ) && victim.IsAlive() )
					{
						damage = MaxF( victim.GetMaxHealth()*0.01, victim.GetMaxHealth() * GetMagicVigil().get_magic_spellpower() * get_spellpower_mult() );
						damage = ClampF ( damage, victim.GetMaxHealth()*0.01, victim.GetMaxHealth()*0.05 );
						damage += damage * get_streams_increase();
						damage += damage * get_overall_mult();
											
						if ( theGame.GetInGameConfigWrapper().GetVarValue('magic_spells', 'spells_rand_dmg') )
						{
							damage *= RandRangeF(1.1, 0.9);
						}
											
						damage *= theTimer.timeDelta;
					
						damage_action_stream = new W3DamageAction in this;
						damage_action_stream.Initialize(thePlayer,victim,this,thePlayer.GetName()+"_sign",EHRT_None,CPS_SpellPower,false, false, true, false );
						damage_action_stream.SetProcessBuffsIfNoDamage(true);
						
						if ( ( (CNewNPC)victim ).IsShielded( thePlayer ) )
						{
							if ( ( (CNewNPC)victim ).GetBehaviorVariable( 'bShieldUp' ) == 0.f )
							{
								( (CNewNPC)victim ).SetBehaviorVariable( 'bShieldUp', 1.f );
							}
							
							if ( ( (CNewNPC)victim ).GetStaminaPercents() > 0.1 )
							{
								( (CNewNPC)victim ).DrainStamina(ESAT_FixedValue, 5 );
							}
							else 
							{
								( (CNewNPC)victim ).ProcessShieldDestruction();
							}
						}
						
						//if ( RandF() < 0.1 )
						{
							/*
							customeffect.effectType = EET_Swarm;
							customeffect.creator = thePlayer;
							customeffect.sourceName = "spells_valerie";
							customeffect.duration = 0.5;
							customeffect.customFXName = 'bla';
							victim.AddEffectCustom(customeffect);
							*/
							damage_action_stream.AddEffectInfo( EET_SpellsSlowDownCritical, 0.5 ); 
						}
						
						damage_action_stream.AddDamage(theGame.params.DAMAGE_NAME_DIRECT, sp_direct_dmg_mod() * damage );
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
						
						if ( VecDistance(thePlayer.GetWorldPosition(), victim.GetWorldPosition()) < 7 )
						{
							GetWitcherPlayer().GainStat( BCS_Vitality, ClampF ( damage, 0, GetWitcherPlayer().GetMaxHealth()*0.0022 ) );
							 
							theGame.GetEntityByTag( 'spells_stream_collision' ).PlayEffectSingle('drain_stream', GetMagicEffectLeft() );
							theGame.GetEntityByTag( 'spells_stream_collision' ).StopEffect('drain_stream');
						}
						
						theGame.damageMgr.ProcessAction( damage_action_stream );
						delete damage_action_stream;
						
						if( !victim.IsAlive() )
						{
							if ( !victim.UsesEssence() )
							{
								effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.blood_explode, true, victim );
								effect.PlayEffect('blood_explode');
								effect.DestroyAfter(5.0);
							}
							effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.runeword_4, true, victim );
							effect.DestroyAfter(2);
						}
						
						theGame.GetEntityByTag( 'spells_stream_collision' ).PlayEffect('smoke');
					}
				}
				
				
				if( theGame.GetWorld().SweepTest( position + castDir, thePlayer.playerAiming.GetThrowPosition(), 0.1, coll, normal, parent.collisions_stream ) )
				{
					lastpos = coll;
					theGame.GetEntityByTag( 'spells_stream_collision' ).Teleport(lastpos);
				}
				else
				{
					theGame.GetEntityByTag( 'spells_stream_collision' ).StopAllEffects();
					theGame.GetEntityByTag( 'spells_stream_collision' ).Teleport(thePlayer.playerAiming.GetThrowPosition());
				}
				/*
				if ( ( EngineTimeToFloat( theGame.GetEngineTime() ) - timestamp ) > 0.15 )
				{
					timestamp = EngineTimeToFloat( theGame.GetEngineTime() );
					quileg_stream.PlayEffect('quileg_stream_act', theGame.GetEntityByTag( 'spells_stream_collision' ) );
					quileg_stream.PlayEffect('quileg_stream_act', theGame.GetEntityByTag( 'spells_stream_collision' ) );
				}
				*/
				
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
	
	
	private entry function pure_form_spell_start()
	{
		var camerastat										: CStaticCamera;
	
		if ( parent.actor && parent.actor.IsAlive() && spells_checkAttitude( parent.actor ) && parent.actor.GetDistanceFromGround( 1.5 ) < 1.f )
		{
			thePlayer.SetVisibility ( false );
			
			thePlayer.SoundEvent("monster_dettlaff_monster_combat_construct_dash_vfx");
		
			effect_entity = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().BloodMoonSpells.bloodmoon_effects, false, thePlayer );
			effect_entity.PlayEffect('bats2');
			effect_entity.DestroyAfter(5);
			
			GetMagicVigil().set_is_in_tel_spell( true );
		
			set_player_invulnerable__vamp_spells();
			
			parent.hardlock = thePlayer.IsHardLockEnabled();
			if ( !parent.hardlock )
			{
				thePlayer.HardLockToTarget(true);
				parent.AddTimer('reset_teleport_hardlock_spells', 0.7 );
				parent.actor = thePlayer.GetTarget();
			}
			
			parent.cameralock_orig = thePlayer.IsCameraLockedToTarget();
			if ( !parent.cameralock_orig )
			{
				thePlayer.LockCameraToTarget(true);
				parent.AddTimer('reset_teleport_camera_spells', 0.7 );
			}
			
			parent.AddTimer('pure_form_spell_end2', 0.8 );
			parent.AddTimer('teleport_spells_remove_timescales', 0.8 );
		
			camerastat = (CStaticCamera)theGame.CreateEntity( getQSSpawner().BloodMoonSpells.camera_cust, theCamera.GetCameraPosition() - theCamera.GetCameraForward()*4, theCamera.GetCameraRotation() );
			camerastat.deactivationDuration = 0.2;
			camerastat.activationDuration = 0.2;
			camerastat.fadeStartDuration = 0.2;
			camerastat.fadeEndDuration = 0.2;
			camerastat.AddTag('stat_cam_test_spell');
			camerastat.Run();
			camerastat.DestroyAfter(2);
			
			theGame.SetTimeScale(0.4, theGame.GetTimescaleSource(ETS_ThrowingAim), theGame.GetTimescalePriority(ETS_ThrowingAim) );
			
			parent.AddTimer('pure_form_spell_end', 0.2 );
		}
		else
		{
			parent.GotoState( 'Vigil_Dreaming' );
		}
	}
	private function set_player_invulnerable__vamp_spells()
	{
		thePlayer.SetImmortalityMode( AIM_Invulnerable, AIC_Combat );
		thePlayer.SetCanPlayHitAnim(false);
		thePlayer.AddBuffImmunity_AllNegative('vamp_spells_teleport', true);
		//thePlayer.EnableCharacterCollisions(false);
	}
	
	event OnLeaveState( nextStateName : name )
	{
	}
}










statemachine class BloodMoonValerieStreamMain
{
	var stamina_cost	: float;
	var stamina_delay	: float;
	
	function init()
	{
		GotoState('BloodMoonValerieStream');
	}
	function deinit()
	{
		GotoState('BloodMoonValerieStreamStop');
	}
}

state BloodMoonValerieStreamStop in BloodMoonValerieStreamMain
{
	event OnEnterState( prevStateName : name )
	{
		theGame.GetEntityByTag( 'spells_stream_collision' ).StopAllEffects();
		theGame.GetEntityByTag( 'spells_stream_collision' ).DestroyAfter(3);
		theGame.GetEntityByTag( 'spells_stream_collision' ).RemoveTag( 'spells_stream_collision' );
		
		GetMagicEffectLeft().SoundEvent("monster_dettlaff_monster_combat_trap_trapped_LP_stop");
		
		delete parent;
	}

}
state BloodMoonValerieStream in BloodMoonValerieStreamMain
{
	event OnEnterState( prevStateName : name )
	{
		if ( !theSound.SoundIsBankLoaded("monster_dettlaff_monster.bnk") )
		{
			theSound.SoundLoadBank( "monster_dettlaff_monster.bnk", false );
		}
		if ( !theSound.SoundIsBankLoaded("magic_yennefer.bnk") )
		{
			theSound.SoundLoadBank( "magic_yennefer.bnk", false );
		}
		
		parent.stamina_cost = CalculateAttributeValue( GetWitcherPlayer().GetSkillAttributeValue( S_Magic_s02, 'stamina_cost_per_sec', false, true ) * 0.5 );
		parent.stamina_cost += parent.stamina_cost * get_stamina_cost_mult_streams(); 
		
		parent.stamina_delay = CalculateAttributeValue( GetWitcherPlayer().GetSkillAttributeValue( S_Magic_s02, 'stamina_delay', false, true ) );
		parent.stamina_delay += parent.stamina_delay * get_stamina_delay_mult(); 
		
		//register_cancel_input_spells();
		
		cast_spells_stream_valerie_custom();
	}
	
	private entry function cast_spells_stream_valerie_custom()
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
		var effectentity, effect, ground		: CEntity;
		var coll, normal						: Vector;
		var lastpos 							: Vector;
		var lastpos2 							: Vector;
		var entities							: array<CGameplayEntity>;
		var	timestamp							: float;
		var colls								: array< name >;
		var customeffect						: SCustomEffectParams;
		var results 							: array<SRaycastHitResult>;
		var res, effect_expl					: CEntity;
		var ind 								: int;
		var min 								: float;
		var can_burn							: bool;
		var tscale								: float;
		
		tscale = theGame.GetTimeScale();
		
		thePlayer.playerAiming.StartAiming( spells_em_bolt() );
		
		effectentity = theGame.CreateEntity( getQSSpawner().BloodMoonSpells.bloodmoon_effects, thePlayer.playerAiming.GetThrowPosition(), thePlayer.GetWorldRotation() );
		effectentity.AddTag('spells_stream_collision');
		
		//GetMagicEffectLeft().PlayEffect('ma_valerie_');GetMagicEffectLeft().PlayEffect('ma_valerie_');
		//GetMagicEffectLeft().PlayEffect('ma_valerie_1');
		
		GetMagicEffectLeft().SoundEvent("monster_dettlaff_monster_combat_trap_trapped_LP");
		
		/*
		GetMagicEffectLeft().SoundEvent("sign_axii_target_guard_loop_end");
		GetMagicEffectLeft().SoundEvent("sign_axii_target_guard_loop_end");
		GetMagicEffectLeft().SoundEvent("sign_axii_target_guard_loop_end");
		GetMagicEffectLeft().SoundEvent("magic_yennefer_necromancy_loop_start");
		GetMagicEffectLeft().SoundEvent("magic_yennefer_necromancy_loop_start");
		GetMagicEffectLeft().SoundEvent("magic_yennefer_necromancy_loop_start");
		*/
		
		while ( true )
		{
			if ( has_stam_for_stream_spells() && thePlayer.GetBehaviorVariable	( 'IsCastingSign' ) == 1 )
			{	
				/*
				if ( tscale != theGame.GetTimeScale() )
				{
					thePlayer.playerAiming.RemoveAimingSloMo();
				}
				*/
				
				thePlayer.CalcEntitySlotMatrix('l_weapon', slotMatrix);
				position = MatrixGetTranslation(slotMatrix);
				
				castDir 		= MatrixGetAxisX( thePlayer.GetBoneWorldMatrixByIndex( thePlayer.GetBoneIndex( 'l_weapon' ) ) );
				targetPosition  = position + ( 40 * castDir );
				
				results.Clear();
				FindActorsAtLine( position, thePlayer.playerAiming.GetThrowPosition(), 0.3f, results );
				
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
					
					victim = (CActor)res;
			
					if ( spells_checkAttitude( victim ) && victim.IsAlive() )
					{
						damage = MaxF( victim.GetMaxHealth()*0.01, victim.GetMaxHealth() * GetMagicVigil().get_magic_spellpower() * get_spellpower_mult() );
						damage = ClampF ( damage, victim.GetMaxHealth()*0.01, victim.GetMaxHealth()*0.05 );
						damage += damage * get_streams_increase();
						damage += damage * get_overall_mult();
											
						if ( theGame.GetInGameConfigWrapper().GetVarValue('magic_spells', 'spells_rand_dmg') )
						{
							damage *= RandRangeF(1.1, 0.9);
						}
											
						damage *= theTimer.timeDelta;
					
						damage_action_stream = new W3DamageAction in this;
						damage_action_stream.Initialize(thePlayer,victim,this,thePlayer.GetName()+"_sign",EHRT_None,CPS_SpellPower,false, false, true, false );
						damage_action_stream.SetProcessBuffsIfNoDamage(true);
						
						if ( ( (CNewNPC)victim ).IsShielded( thePlayer ) )
						{
							if ( ( (CNewNPC)victim ).GetBehaviorVariable( 'bShieldUp' ) == 0.f )
							{
								( (CNewNPC)victim ).SetBehaviorVariable( 'bShieldUp', 1.f );
							}
							
							if ( ( (CNewNPC)victim ).GetStaminaPercents() > 0.1 )
							{
								( (CNewNPC)victim ).DrainStamina(ESAT_FixedValue, 5 );
							}
							else 
							{
								( (CNewNPC)victim ).ProcessShieldDestruction();
							}
						}
						
						//if ( RandF() < 0.1 )
						{
							/*
							customeffect.effectType = EET_Swarm;
							customeffect.creator = thePlayer;
							customeffect.sourceName = "spells_valerie";
							customeffect.duration = 0.5;
							customeffect.customFXName = 'bla';
							victim.AddEffectCustom(customeffect);
							*/
							damage_action_stream.AddEffectInfo( EET_SpellsSlowDownCritical, 0.5 ); 
						}
						
						damage_action_stream.AddDamage(theGame.params.DAMAGE_NAME_DIRECT, sp_direct_dmg_mod() * damage );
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
						
						if ( VecDistance(thePlayer.GetWorldPosition(), victim.GetWorldPosition()) < 7 )
						{
							GetWitcherPlayer().GainStat( BCS_Vitality, ClampF ( damage, 0, GetWitcherPlayer().GetMaxHealth()*0.0022 ) );
							 
							theGame.GetEntityByTag( 'spells_stream_collision' ).PlayEffectSingle('drain_stream', GetMagicEffectLeft() );
							theGame.GetEntityByTag( 'spells_stream_collision' ).StopEffect('drain_stream');
						}
						
						theGame.damageMgr.ProcessAction( damage_action_stream );
						delete damage_action_stream;
						
						if( !victim.IsAlive() )
						{
							if ( !victim.UsesEssence() )
							{
								effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.blood_explode, true, victim );
								effect.PlayEffect('blood_explode');
								effect.DestroyAfter(5.0);
							}
							effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.runeword_4, true, victim );
							effect.DestroyAfter(2);
						}
						
						theGame.GetEntityByTag( 'spells_stream_collision' ).PlayEffect('smoke');
					}
				}
				
				
				if( theGame.GetWorld().SweepTest( position + castDir, thePlayer.playerAiming.GetThrowPosition(), 0.1, coll, normal, GetMagicVigil().collisions_stream ) )
				{
					lastpos = coll;
					theGame.GetEntityByTag( 'spells_stream_collision' ).Teleport(lastpos);
				}
				else
				{
					theGame.GetEntityByTag( 'spells_stream_collision' ).StopAllEffects();
					theGame.GetEntityByTag( 'spells_stream_collision' ).Teleport(thePlayer.playerAiming.GetThrowPosition());
				}
				/*
				if ( ( EngineTimeToFloat( theGame.GetEngineTime() ) - timestamp ) > 0.15 )
				{
					timestamp = EngineTimeToFloat( theGame.GetEngineTime() );
					quileg_stream.PlayEffect('quileg_stream_act', theGame.GetEntityByTag( 'spells_stream_collision' ) );
					quileg_stream.PlayEffect('quileg_stream_act', theGame.GetEntityByTag( 'spells_stream_collision' ) );
				}
				*/
				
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
}





statemachine class SpellsVampiricFlameSword extends CGameplayEntity 
{	
	var addSword				: SpellsVampiricFlameSword;
	var attachedToBlades		: bool;
	var attachedToSPBlade		: bool;
	var euler_sword			: EulerAngles;
	var effectActive			: bool;
	var attMod					: float;
	var soundDummyRes				: CEntityTemplate;
	
	function vampiricRend()
	{
		var i 									: int;
		var rendActors							: array<CActor>;
		var rendVictim							: CActor;
		var pillarRes							: CEntityTemplate;
		var lineProj							: rendVampiricFlame;
	
		attMod = thePlayer.GetSpecialAttackTimeRatio();
		
		if ( !theSound.SoundIsBankLoaded("monster_golem_ifryt.bnk") )
		{
			theSound.SoundLoadBank( "monster_golem_ifryt.bnk", true );
		}
	
		pillarRes 		= getQSSpawner().BloodMoonSpells.blood_moon_sword_rend;
		soundDummyRes 	= getQSSpawner().CommonSpells.dummy_light_ent;
	
		lineProj = (rendVampiricFlame)theGame.CreateEntity( pillarRes, TraceFloor( thePlayer.GetWorldPosition() + thePlayer.GetWorldForward()*2 ) );
		lineProj.setTarget( rendVictim, attMod );
		lineProj.PlayEffect('init');
		lineProj.DestroyAfter(3);
		lineProj.SoundEvent("fx_fire_geralt_fire_hit");
	
		rendActors = thePlayer.GetNPCsAndPlayersInRange(20, , , FLAG_OnlyAliveActors );
		
		for( i = 0; i < rendActors.Size(); i += 1 )
		{
			rendVictim = rendActors[i];
			if ( spells_checkAttitude( rendVictim ) )
			{
				lineProj = (rendVampiricFlame)theGame.CreateEntity( pillarRes, TraceFloor( thePlayer.GetWorldPosition() + thePlayer.GetWorldForward()*2 ) );
				lineProj.setTarget( rendVictim, attMod );
			}
		}
	}
	
	function Spells_internalDestroySword()
	{
		//theGame.witcherLog.AddMessage("Spells_internalDestroySword");
		if ( HasTag('spells_vampiricflame_sword_first') )
		{
			SPGetVampiricFlame_2().Spells_internalDestroySword();
		}
		if ( HasTag('spells_vampiricflame_sword_second') )
		{
			BreakAttachment();
			Teleport( Vector( 0, 0, 0 ) );
		}
		
		//GotoState('SpellsMeteorFireSword_StateEmpty');
		RemoveTag('spells_vampiricflame_sword_first');
		RemoveTag('spells_vampiricflame_sword_second');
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
		SPGetFlameOfDawn_1().Spells_internalDestroySword();
		SPGetFlameOfDawn_2().Spells_internalDestroySword();
		
		AddTimer('watcher', 0.01, true );
		AddTimer('play_effect', 0.2, true );
		effectActive = true;
		
		SoundEvent("fx_monster_nest_fire_small_start");
	}
	
	timer function goto_state(deltaTime : float, id : int) 
	{
		if ( HasTag('spells_vampiricflame_sword_first') )
		{
			GotoState('SpellsMeteorFireSword_State');
		}
	}
	
	timer function play_effect(deltaTime : float, id : int) 
	{
		PlayEffect('1');
		//PlayEffect('2');
		if ( GetMagicAddCombat().active && GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Spear' && HasTag('spells_vampiricflame_sword_first') )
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
		
	
		if ( HasTag('spells_vampiricflame_sword_first') )
		{
			if ( GetMagicAddCombat().active && GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Blades' )
			{	
				if ( !attachedToBlades && !SPGetVampiricFlame_2() && !attachedToSPBlade )
				{
					//theGame.witcherLog.AddMessage("attachedToBlades YES");
				
					attachedToBlades = true;
				
					addSword = (SpellsVampiricFlameSword)theGame.CreateEntity( getQSSpawner().BloodMoonSpells.blood_moon_sword, thePlayer.GetWorldPosition() );
					addSword.CreateAttachment( GetMagicAddCombat().l_bladeA, 'trail', Vector( 0, 0, -0.6 ) );
					addSword.AddTag('spells_vampiricflame_sword_second');
					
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
					
					SPGetVampiricFlame_2().Spells_internalDestroySword();
					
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
			SPGetVampiricFlame_1().Spells_internalDestroySword();
			SPGetVampiricFlame_2().Spells_internalDestroySword();
		}
	}
}
function SPGetVampiricFlame_1() : SpellsVampiricFlameSword
{
	var sword 			 : SpellsVampiricFlameSword;
	
	sword = (SpellsVampiricFlameSword)theGame.GetEntityByTag( 'spells_vampiricflame_sword_first' );
	return sword;
}
function SPGetVampiricFlame_2() : SpellsVampiricFlameSword
{
	var sword 			 : SpellsVampiricFlameSword;
	
	sword = (SpellsVampiricFlameSword)theGame.GetEntityByTag( 'spells_vampiricflame_sword_second' );
	return sword;
}

class SpiritualBladeLine extends W3TraceGroundProjectile
{
	var action 				: W3DamageAction;
	var damage 				: float;
	var spellpower_final 	: float;

	event OnSpawned( spawnData : SEntitySpawnData )
	{	
		samplingFreq = 0.08f;
	}
	
	event OnProjectileCollision( pos, normal : Vector, collidingComponent : CComponent, hitCollisionsGroups : array< name >, actorIndex : int, shapeIndex : int )
	{
		var attAction							: W3Action_Attack;
		var target								: CActor;
		var damage_value						: float;
	
		if ( !isActive || IsStopped() )
		{
			return true;
		}
		
		if(collidingComponent)
			victim = (CGameplayEntity)collidingComponent.GetEntity();
		else
			victim = NULL;
		
		super.OnProjectileCollision(pos, normal, collidingComponent, hitCollisionsGroups, actorIndex, shapeIndex);
		
		if ( victim && !collidedEntities.Contains(victim) && victim != thePlayer && spells_checkAttitude( (CActor)victim ) && victim.IsAlive())
		{
			target = (CActor)victim;
		
			damage_value = get_damage_value_for_cone_far( target, get_spellpower_spells( true ) );
			
			action =  new W3DamageAction in this;
			action.Initialize(thePlayer,target,this,thePlayer.GetName()+"_sign",EHRT_None,CPS_Undefined,false, false, true, false );
			action.SetProcessBuffsIfNoDamage(true);
			action.SetHitEffect('');
			action.SetHitEffect('', true );
			action.SetHitEffect('', false, true);
			action.SetHitEffect('', true, true);
			action.SetHitReactionType(EHRT_Heavy);
			action.SetHitAnimationPlayType(EAHA_Default);
			
			action.AddDamage( theGame.params.DAMAGE_NAME_ELEMENTAL, sp_elem_dmg_mod() * damage_value * 0.5 );
			action.AddDamage( theGame.params.DAMAGE_NAME_FIRE, 		sp_fire_dmg_mod() * damage_value * 0.5 );
			action.AddEffectInfo( EET_Bleeding, RandRangeF( 4.5, 2 ) );
			
			if ( spells_can_dismember( target ) )
			{
				action.SetForceExplosionDismemberment();
			}
			
			theGame.damageMgr.ProcessAction( action );
			delete action;
		}
	}
}


statemachine class rendVampiricFlame extends CEntity
{
	var range 							: float;
	var actor 							: CActor;
	var testPos						: Vector;
	var actorWasSet					: bool;
	var sound							: CEntity;
	var SpecialAttackTimeRatio		: float;
	
	event OnSpawned( spawnData : SEntitySpawnData )
	{
		
	}	
	
	function setTarget( act : CActor, attMod : float )
	{
		actor = act;
		
		if ( actor )
		{
			SpecialAttackTimeRatio = attMod;
		
			sound = theGame.CreateEntity( SPGetVampiricFlame_1().soundDummyRes, GetWorldPosition() );
			sound.CreateAttachment( this );
		
			actorWasSet = true;
			GotoState('rendVampiricFlame_state');
		}
		
		
		AddTimer('destroyFlame', 30 );
	}
}

state rendVampiricFlame_state in rendVampiricFlame
{
	var pos							: Vector;
	var targetPos						: Vector;
	var currentPos						: Vector;
	var	speed 							: float;
	var distTo							: float;
	var vecTo							: Vector;
	var rotation 						: EulerAngles;
	
	var	normalOscillationSpeed		: float;
	var currentOscillation			: float;
	var normalToTarget				: Vector;
	var direction						: float;
	var normalOscillation				: float;
	var normalOscillationRange		: SRangeF;
	
	var currentTime					: float;
	var timeStart						: float;
	var timestamp						: float;
	var timestampS						: float;
	
	var ready							: bool;

	event OnEnterState( prevStateName : name )
	{
		parent.PlayEffect('main2');
	
		speed 				= 0.5;
		
		normalOscillationRange.min 	= -0.3;
		normalOscillationRange.max 	= 0.3;
		normalOscillationSpeed		= 0.5;
		
		if ( RandF() > 0.5f)
		{
			normalOscillation = normalOscillationRange.max;
		}
		else 
		{
			normalOscillation = normalOscillationRange.min;
		}
		
		rendVampiricFlame_Process();
	}
	
	entry function rendVampiricFlame_Process()
	{
		timeStart  = theGame.GetEngineTimeAsSeconds();
		ready		= false;
		
		while( true )
		{
			moveFlame();
			
			Sleep( 0.0001 );
		}
	}
	
	latent function moveFlame()
	{
		if ( !parent.actor.IsAlive() )
		{
			ProcessStop();
		}
	
		if ( parent.actor.IsAlive() && parent.actor.GetDistanceFromGround( 1.5 ) < 1.5f )
		{
			//targetPos = parent.actor.PredictWorldPosition( 1 );
			targetPos = parent.actor.GetWorldPosition();
		}
		else
		{
			return;
		}
		
		currentTime 		= theGame.GetEngineTimeAsSeconds();
	
		currentPos			= parent.GetWorldPosition();
		vecTo 				= targetPos - currentPos;
		rotation 			= VecToRotation( vecTo );
		rotation.Pitch 	= 0.0;
		rotation.Roll 		= 0.0;
		
		distTo = VecDistanceSquared( currentPos, targetPos );
		
		if ( !ready )
		{
			if ( ( currentTime - timeStart ) > 2 )
			{
				ready = true;
			}
		}
		
		if ( ( currentTime - timestampS ) > 2 )
		{
			timestampS = currentTime;
			parent.sound.SoundEvent("monster_golem_ifryt_vfx_proj_fire_line_loop_start");
		}
		
		if ( distTo < 4*4 && ready )
		{
			speed = 10;
			if ( ( currentTime - timestamp ) > 0.01 )
			{
				timestamp = currentTime;
				parent.PlayEffect('main');
			}
		}
		else
		{
			if ( ( currentTime - timestamp ) > 0.02 )
			{
				timestamp = currentTime;
				parent.PlayEffect('main');
			}
		
			if( normalOscillationRange.min != normalOscillationRange.max )
			{
				if( ( currentOscillation / normalOscillation ) > 0 && AbsF( AbsF( currentOscillation ) - AbsF( normalOscillation ) ) < 0.1f )
				{
					if( normalOscillation == normalOscillationRange.min )
						normalOscillation = normalOscillationRange.max;
					else
						normalOscillation = normalOscillationRange.min;
				}
				currentOscillation = InterpConstTo_F(  currentOscillation, normalOscillation, theTimer.timeDelta, normalOscillationSpeed );
			}
			normalToTarget 	= VecCross( vecTo, Vector( 0,0,1 ) );
			normalToTarget	= VecNormalize( normalToTarget );
			direction			= currentOscillation;

			currentPos 		= currentPos + normalToTarget *  direction;
		}
		
		pos 				= Spells_TraceFloor_Terrain( InterpTo_V( currentPos, targetPos, theTimer.timeDelta, speed ) );
		
		parent.TeleportWithRotation( pos, rotation );
		
		if ( distTo < 0.5*0.5 && ready )
		{
			ProcessEnd();
		}
	}
	
	entry function ProcessEnd()
	{
		var damage_action					: W3DamageAction;
		var damage_value					: float;
		var effect							: CEntity;
	
		parent.Teleport( targetPos );
		parent.sound.Destroy();
		parent.StopAllEffects();
		parent.PlayEffect('attack');
		parent.SoundEvent("monster_golem_ifryt_vfx_proj_fire_line");
		
		damage_value = get_swords_damage_light();
		//theGame.witcherLog.AddMessage("damage " + damage_value );
		damage_value += damage_value * parent.SpecialAttackTimeRatio;
		//theGame.witcherLog.AddMessage("damage calc " + damage_value );
		
		damage_action =  new W3DamageAction in this;
		damage_action.Initialize(thePlayer,parent.actor,thePlayer,thePlayer.GetName()+"_sign",EHRT_None,CPS_Undefined,false, false, true, false );
		damage_action.SetProcessBuffsIfNoDamage(true);
		damage_action.SetHitReactionType(EHRT_Heavy);
		damage_action.SetHitEffect('');
		damage_action.SetHitEffect('', true );
		damage_action.SetHitEffect('', false, true);
		damage_action.SetHitEffect('', true, true);
		damage_action.SetHitAnimationPlayType(EAHA_Default);
		
		damage_action.AddDamage( theGame.params.DAMAGE_NAME_FIRE, sp_fire_dmg_mod() * damage_value * 0.5 );
		
		damage_action.AddEffectInfo( EET_Bleeding, RandRangeF( 9, 1 ) );
		
		if ( spells_can_dismember( parent.actor ) )
		{
			damage_action.SetForceExplosionDismemberment();
		}
		
		theGame.damageMgr.ProcessAction( damage_action );
		delete damage_action;
		
		effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.swordless_hits, true, parent.actor );
		effect.PlayEffect( 'blood_moon_sword_hit' );
		effect.DestroyAfter(5);
		
		parent.DestroyAfter(5);
		
		//theGame.witcherLog.AddMessage("ProcessEnd " );
	}
	
	entry function ProcessStop()
	{
		parent.sound.Destroy();
		parent.StopAllEffects();
		
		parent.DestroyAfter(5);
		
		//theGame.witcherLog.AddMessage("ProcessStop " );
	}
}