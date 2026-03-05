state OldGodsSpells in W3MagicVigil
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
	var ents_destroy									: array< CEntity >;
	var duration										: float;
	var CustomEffect									: SCustomEffectParams;
	var castDir											: Vector;
	var targetPosition									: Vector;
	var stormbase										: W3SpellsStorm;
	var anim_names										: array<name>;
	var anim_names_l                             		: array<name>;
	var anim_names_r                               	: array<name>;
	var anim_name										: name;
	var effectTrails									: array< CEntity >;
	
	event OnEnterState( prevStateName : name )
	{
		if ( !theSound.SoundIsBankLoaded("magic_sorceress.bnk") )
		{
			theSound.SoundLoadBank( "magic_sorceress.bnk", false );
		}
		if ( !theSound.SoundIsBankLoaded("amb_dyn_bob_electric_cage.bnk") )
		{
			theSound.SoundLoadBank( "amb_dyn_bob_electric_cage.bnk", false );
		}
		if ( !theSound.SoundIsBankLoaded("magic_keira.bnk") )
		{
			theSound.SoundLoadBank( "magic_keira.bnk", false );
		}
		if ( !theSound.SoundIsBankLoaded("magic_man_mage.bnk") )
		{
			theSound.SoundLoadBank( "magic_man_mage.bnk", false );
		}
		if ( !theSound.SoundIsBankLoaded("fx_enviro.bnk") )
		{
			theSound.SoundLoadBank( "fx_enviro.bnk", false );
		}
		if ( !theSound.SoundIsBankLoaded("sq_sk_205.bnk") )
		{
			theSound.SoundLoadBank( "sq_sk_205.bnk", false );
		}
		if ( !theSound.SoundIsBankLoaded("ep2_mutations_02.bnk") )
		{
			theSound.SoundLoadBank( "ep2_mutations_02.bnk", false );
		}
	
		//if ( parent.spell_name == 'winter_souls_tornado' )
		//{
		//	thePlayer.AddCustomOrientationTarget( OT_CameraOffset, 'MagicSpells' );
		//}
		//else
		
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
		
		if ( !parent.storm_is_active && parent.spell_name == 'old_gods_storm' )
		{
			thePlayer.SoundEvent('sq_sk_205_short_gusty');thePlayer.SoundEvent('sq_sk_205_short_gusty');thePlayer.SoundEvent('sq_sk_205_short_gusty');
		}
		
		if ( parent.spell_name == 'ardent' )
		{
			ardent_spell_old_gods();
		}
	}
	
	private entry function ardent_spell_old_gods()
	{
		var movementAdjustor	: CMovementAdjustor;
		var ticket 				: SMovementAdjustmentRequestTicket;
	
		var sleep0, sleep1, blend_in, sleeprotate, sleepslide		: float;
		var anim_num,count				: int;
		var left						: bool;
		var slow_val					: float;
	
		parent.ardent_action = true;
	
		
		sleepslide = 0.5;
		blend_in  = 0.5;
		sleep0 = 0.4;
		sleep1 = 0.5;
	
		//parent.LockEntryFunction(true);
		parent.RemoveTimer( 'safelock_reset_state' );
	
		if ( parent.actor && parent.actor.IsAlive() 
			&& spells_checkAttitude( parent.actor ) 
			&& parent.actor.GetDistanceFromGround( 1.5 ) < 1.f 
			&& thePlayer.IsEnemyVisible( parent.actor )
			&& parent.actor.GetGameplayVisibility()
			)
		{
			if ( !theSound.SoundIsBankLoaded("monster_dettlaff_vampire.bnk") )
			{
				theSound.SoundLoadBank( "monster_dettlaff_vampire.bnk", false );
			}
		
			parent.slow_id_ardent = -1;
		
			Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
		
			/*
			thePlayer.SoundEvent("sign_yrden_warmup");
			thePlayer.SoundEvent("sign_yrden_warmup");
			thePlayer.SoundEvent("sign_yrden_warmup");
			*/
			thePlayer.SoundEvent("monster_dettlaff_vampire_movement_whoosh_med");
			
			gather_anims_ardent();
		
			movementAdjustor = thePlayer.GetMovingAgentComponent().GetMovementAdjustor();
			
			create_ardent_body_trails(10);
			thePlayer.PlayEffect('him_smoke_ardent');
			thePlayer.GetRootAnimatedComponent().SetUseExtractedMotion(false);
			
			thePlayer.SetImmortalityMode( AIM_Invulnerable, AIC_Combat );
			thePlayer.SetCanPlayHitAnim(false);
			thePlayer.AddBuffImmunity_AllNegative('ardent_spell', true);

			GetMagicVigil().set_is_in_custom_anim ( true );
			register_cancel_input_spells();
			parent.can_interrupt = false;
			
			parent.sett.blendIn = 0.05f;
			parent.sett.blendOut = 0.5f;
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_geralt_sword_repel_lp_bash_edit', 'PLAYER_SLOT', parent.sett );
		
		
			movementAdjustor.CancelAll();
			ticket = movementAdjustor.CreateNewRequest( 'ardent_sliding' );
			movementAdjustor.MaxRotationAdjustmentSpeed(ticket, 1000000.f);
			movementAdjustor.AdjustmentDuration(ticket, sleepslide / thePlayer.GetAnimationTimeMultiplier() );
			//movementAdjustor.AdjustLocationVertically( ticket, true );
			movementAdjustor.SlideTowards(ticket, parent.actor, 1.f );
			movementAdjustor.RotateTowards(ticket,parent.actor);
		
			Sleep ( sleep0*0.7 / thePlayer.GetAnimationTimeMultiplier() );
		
			deAttach_ardent_trails();
			parent.dodge_lock = true;
		
			Sleep ( sleep0*0.3 / thePlayer.GetAnimationTimeMultiplier() );
		
			slow_val = 0.1;
			
			if ( !thePlayer.HasBuff( EET_Blizzard ) )
			{
				theGame.SetTimeScale( slow_val, theGame.GetTimescaleSource(ETS_ThrowingAim), theGame.GetTimescalePriority(ETS_ThrowingAim) );
				if ( !thePlayer.HasBuff( EET_EyeOfTheStorm ) )
				{
					parent.slow_id_ardent = thePlayer.SetAnimationSpeedMultiplier( 1.5 / theGame.GetTimeScale() );
				}
			}
		
			parent.actor.EnablePathEngineAgent(false);
			
			parent.can_interrupt = true;
			
			parent.sett.blendIn = blend_in;
			parent.sett.blendOut = 0.5f;
			//count = 0;
			for( i = 0; i < 10; i += 1 )
			{
				if ( parent.actor.IsAlive() )
				{
					if ( i == 0 )
					{
						anim_num = RandRange( anim_names.Size(), 1 );	
						anim_name = anim_names[ anim_num ];
						
						//theGame.witcherLog.AddMessage( "first anim " );
					}
					else
					{
						if ( StrContains( NameToString( anim_name ), "lp" ) && anim_names_r.Size() > 0 )
						{
							anim_num = RandRange( anim_names_r.Size() );	
							anim_name = anim_names_r[ anim_num ];
							anim_names_r.EraseFast( anim_num );
						}
						else
						if ( StrContains( NameToString( anim_name ), "rp" ) && anim_names_l.Size() > 0 )
						{
							anim_num = RandRange( anim_names_l.Size() );	
							anim_name = anim_names_l[ anim_num ];
							anim_names_l.EraseFast( anim_num );
						}
						else
						{
							break;
						}
					}
					
					anim_names.EraseFast( anim_num );
					thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( anim_name, 'PLAYER_SLOT', parent.sett );
					Sleep( sleep1 / thePlayer.GetAnimationTimeMultiplier() );
					deal_damage_ardent( parent.actor );
					//count += 1;
					//theGame.witcherLog.AddMessage( count );
				}
				else
				{
					break;
				}
			}
			
			parent.ardent_end();
			parent.ardent_action = false;
			Sleep ( 1 / thePlayer.GetAnimationTimeMultiplier() );
		}
		
		parent.ardent_action = false;
		//parent.LockEntryFunction(false);
		parent.GotoState( 'Vigil_Dreaming' );
	}
	
	private function deal_damage_ardent( target : CActor )
	{
		var disable_force_dis	: bool;
		var wound 				: name;
		var temp 				: CR4Player;
		var effect				: CEntity;
		var animData			: CPreAttackEventData;
		var attAction 			: W3Action_Attack;
	
		//animData = GetMagicVigil().tempPreAttackAnimData;
	
		position = target.GetBoneWorldPosition( spells_get_pelvis_name( target ) );		
		rotation = thePlayer.GetInventory().GetItemEntityUnsafe(thePlayer.GetInventory().GetCurrentlyHeldSword()).GetWorldRotation();
		
		effect = theGame.CreateEntity( getQSSpawner().CommonSpells.assassin_dodge, position, rotation );
		effect.PlayEffect('assassin_slash_quen');
		effect.DestroyAfter(3);
		/*
		target.AddAbility( 'DisableFinishers', true );
		thePlayer.AddAbility( 'ForceDismemberment' );
		
		attAction = new W3Action_Attack in theGame.damageMgr;
		attAction.Init( (CGameplayEntity)thePlayer, target, thePlayer, thePlayer.GetInventory().GetItemFromSlot( 'r_weapon' ), 
		theGame.params.ATTACK_NAME_LIGHT, thePlayer.GetName(), EHRT_Light, false, false, theGame.params.ATTACK_NAME_LIGHT, animData.swingType, animData.swingDir, true, false, false, false,,,,,);
		
		damage_value = attAction.GetDamageValueTotal();
		
		attAction.SetSoundAttackType( 'wpn_stab' );
		theGame.damageMgr.ProcessAction( attAction );	
		delete attAction;
		
		target.RemoveAbility( 'DisableFinishers' );
		thePlayer.RemoveAbility( 'ForceDismemberment' );
		*/
		
		target.AddAbility( 'DisableFinishers', true );
		
		damage_action = new W3DamageAction in this;
		damage_action.Initialize(thePlayer,target,this,thePlayer.GetName()+"_sign",EHRT_Heavy,CPS_AttackPower,true, false, false, false );
		damage_action.SetProcessBuffsIfNoDamage(true);
		damage_action.SetSuppressHitSounds(true);
		
		//if ( GetAssassinChain() || thePlayer.HasBuff( EET_LukatielSword ) )
		//{
			effect.SoundEvent("cmb_play_hit_light");
		//}
		
		//damage_action.AddEffectInfo( EET_Stagger ); 
		
		damage_value = get_swords_damage_light();
		damage_value *= 0.2;
		//theGame.witcherLog.AddMessage( damage_value );
		damage_action.AddDamage(theGame.params.DAMAGE_NAME_DIRECT, damage_value );
		
		if ( ger_random_wound( target, wound  ) )
		{
			temp = thePlayer;
			temp.forceDismember = true;
			temp.forceDismemberName = wound;
			temp.forceDismemberChance = 100;
			temp.forceDismemberExplosion = false;
			
			disable_force_dis = true;
		}
		
		theGame.damageMgr.ProcessAction( damage_action );
		damage_action.SetSuppressHitSounds(false);
		delete damage_action;
		
		if ( disable_force_dis ) 
		{
			temp.forceDismember = false;
			disable_force_dis = false;
		}
		
		target.RemoveAbility( 'DisableFinishers' );
	}
	
	private function create_ardent_body_trails( stoptime : float )	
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
		
		for( i = 0; i < bonenames.Size(); i += 1 )
		{
			effect_entity = SpellsCreateFXEntityAtBoneTemp( getQSSpawner().OldGodsSpells.old_gods_effects, bonenames[i], true, thePlayer );
			effect_entity.PlayEffect('trails_ardent');
			effect_entity.StopAllEffects();
			effect_entity.DestroyAfter( stoptime + 4 );
			effect_entity.AddTag('ardent_body_trails_effects_spells');
			effectTrails.PushBack( effect_entity );
		}
	}
	private function deAttach_ardent_trails()	
	{
		for( i = 0; i < effectTrails.Size(); i += 1 )
		{
			effectTrails[i].BreakAttachment();
		}
	}
	
	private function gather_anims_ardent()
	{
		anim_names.Clear();
		anim_names_l.Clear();
		anim_names_r.Clear();
		
		anim_names.PushBack( 'man_geralt_sword_attack_fast_1_lp_40ms' );		
		anim_names.PushBack( 'man_geralt_sword_attack_fast_1_rp_40ms' );
		anim_names.PushBack( 'man_geralt_sword_attack_fast_2_lp_40ms' );
		anim_names.PushBack( 'man_geralt_sword_attack_fast_2_rp_40ms' );		
		anim_names.PushBack( 'man_geralt_sword_attack_fast_3_lp_40ms' );
		anim_names.PushBack( 'man_geralt_sword_attack_fast_3_rp_40ms' );
		anim_names.PushBack( 'man_geralt_sword_attack_fast_4_lp_40ms' );
		anim_names.PushBack( 'man_geralt_sword_attack_fast_4_rp_40ms' );		
		anim_names.PushBack( 'man_geralt_sword_attack_fast_5_lp_40ms' );
		anim_names.PushBack( 'man_geralt_sword_attack_fast_5_rp_40ms' );
		anim_names.PushBack( 'man_geralt_sword_attack_fast_6_lp_40ms' );
		anim_names.PushBack( 'man_geralt_sword_attack_fast_6_rp_40ms' );		
		anim_names.PushBack( 'man_geralt_sword_attack_fast_7_lp_40ms' );
		anim_names.PushBack( 'man_geralt_sword_attack_fast_7_rp_40ms' );
		anim_names.PushBack( 'man_geralt_sword_attack_fast_8_rp_40ms' );
		anim_names.PushBack( 'man_geralt_sword_attack_fast_9_lp_40ms' );

		anim_names_l.PushBack( 'man_geralt_sword_attack_fast_1_lp_40ms' );		
		anim_names_l.PushBack( 'man_geralt_sword_attack_fast_2_lp_40ms' );
		anim_names_l.PushBack( 'man_geralt_sword_attack_fast_3_lp_40ms' );
		anim_names_l.PushBack( 'man_geralt_sword_attack_fast_4_lp_40ms' );
		anim_names_l.PushBack( 'man_geralt_sword_attack_fast_5_lp_40ms' );
		anim_names_l.PushBack( 'man_geralt_sword_attack_fast_6_lp_40ms' );
		anim_names_l.PushBack( 'man_geralt_sword_attack_fast_7_lp_40ms' );
		anim_names_l.PushBack( 'man_geralt_sword_attack_fast_9_lp_40ms' );
		
		anim_names_r.PushBack( 'man_geralt_sword_attack_fast_1_rp_40ms' );
		anim_names_r.PushBack( 'man_geralt_sword_attack_fast_2_rp_40ms' );		
		anim_names_r.PushBack( 'man_geralt_sword_attack_fast_3_rp_40ms' );
		anim_names_r.PushBack( 'man_geralt_sword_attack_fast_4_rp_40ms' );		
		anim_names_r.PushBack( 'man_geralt_sword_attack_fast_5_rp_40ms' );
		anim_names_r.PushBack( 'man_geralt_sword_attack_fast_6_rp_40ms' );		
		anim_names_r.PushBack( 'man_geralt_sword_attack_fast_7_rp_40ms' );
		anim_names_r.PushBack( 'man_geralt_sword_attack_fast_8_rp_40ms' );
	}
	
	
	event OnCastSpellAnimation( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
	{
		if ( animEventName == 'cast_begin' )
		{
		}
		if ( animEventName == 'cast_throw' )
		{
			cast_spells_oldgods();
			if ( parent.spell_name != 'winter_souls_tornado' )
			{
				thePlayer.RemoveCustomOrientationTarget( 'MagicSpells' );
			}
		}
		if ( animEventName == 'cast_end' )
		{
			cast_spells_sunspear();
			parent.GotoState( 'Vigil_Dreaming' );
		}
	}
	
	
	private function cast_spells_oldgods()
	{
		var basePos, pos			: Vector;
		var rot 					: EulerAngles;
		var spikeEnt				: CEntity;
		var PositionLocal			: Vector;
		var PositionGlobal			: Vector;
		var polarAngle, unitAngle 	: float;
		var radius, angle		 	: float;
		var effect_expl				: CEntity;
		
		switch( parent.spell_name )
		{
			case 'old_gods_storm':
				{
					if ( !parent.storm_is_active && parent.spell_name == 'old_gods_storm' )
					{
						stormbase = (W3SpellsStorm)theGame.CreateEntity( getQSSpawner().OldGodsSpells.old_gods_storm_effect, thePlayer.GetWorldPosition(), thePlayer.GetWorldRotation() );
						stormbase.AddTag('old_gods_storm_base');
						stormbase.PushState('OldGodsStorm');
						
						Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
					}
				}

				break;
			case 'old_gods_stream':
				{
					parent.templatename = "dlc\magicspellsrev\data\entities\old_gods.w2ent";
					
					main_effect = (CEntity)theGame.CreateEntity( getQSSpawner().OldGodsSpells.old_gods, thePlayer.GetWorldPosition() );
					main_effect.PlayEffect('old_gods_stream');
					main_effect.CreateAttachment( thePlayer, 'l_weapon');
					main_effect.AddTag('spells_alt_stream');
					
					parent.stamina_cost = CalculateAttributeValue( GetWitcherPlayer().GetSkillAttributeValue( parent.signskill, 'stamina_cost_per_sec', false, true ) * 0.5 );
					parent.stamina_cost += parent.stamina_cost * get_stamina_cost_mult_streams(); 
					
					parent.stamina_delay = CalculateAttributeValue( GetWitcherPlayer().GetSkillAttributeValue( parent.signskill, 'stamina_delay', false, true ) );
					parent.stamina_delay += parent.stamina_delay * get_stamina_delay_mult(); 
					
					register_cancel_input_spells();
					
					parent.stream_hits.Clear();
					
					cast_spells_stream_oldgods();
				}

				break;
			case 'electric_blast':
				{
					
					position = thePlayer.GetWorldPosition() + thePlayer.GetWorldForward();
					position = TraceFloor( position );
					position.Z += 1.5;
					
					parent.templatename = "dlc\magicspellsrev\data\entities\old_gods_blast.w2ent";
					main_effect = (CEntity)theGame.CreateEntity( getQSSpawner().OldGodsSpells.old_gods_blast, position, thePlayer.GetWorldRotation() );
					main_effect.PlayEffect( 'blast_lv2' );
					main_effect.StopEffect( 'blast_lv2' );
					
					main_effect.PlayEffect( 'blast_lv1' );
					main_effect.PlayEffect( 'blast_lv11' );
					
					main_effect.DestroyAfter(10);
					
					Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
				
					thePlayer.PlayEffect('mutation_1_quen_power');
					main_effect.SoundEvent('magic_keira_lightning');
					main_effect.SoundEvent('fx_other_lightning_pre_2s');
					
					GCameraShake( 0.4, true, position, 30.0f);
					
					actors = thePlayer.GetNPCsAndPlayersInRange( 8.1, 100, ,  FLAG_OnlyAliveActors);
					for( i = 0; i < actors.Size(); i += 1 )
					{
						target = (CActor)actors[i];
						if ( spells_checkAttitude( target ) )
						{
							damage_value = get_damage_value_for_blasts( target, GetMagicVigil().get_magic_spellpower() );
							
							damage_action =  new W3DamageAction in this;
							damage_action.Initialize(thePlayer,target,this,thePlayer.GetName()+"_sign",EHRT_None,CPS_Undefined,false, false, true, false );
							damage_action.SetProcessBuffsIfNoDamage(true);
							damage_action.SetHitReactionType(EHRT_Heavy);
							damage_action.SetHitEffect('');
							damage_action.SetHitEffect('', true );
							damage_action.SetHitEffect('', false, true);
							damage_action.SetHitEffect('', true, true);
							damage_action.SetHitAnimationPlayType(EAHA_Default);
							
							damage_action.AddDamage( theGame.params.DAMAGE_NAME_SHOCK, sp_shock_dmg_mod() * damage_value );
							damage_action.AddEffectInfo( EET_Stagger );
							
							if ( spells_can_dismember( target ) )
							{
								damage_action.SetForceExplosionDismemberment();
							}
							
							effect_entity = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.explosions, true, target );
							effect_entity.PlayEffect( 'old_gods_hit' );
							effect_entity.DestroyAfter(5);
							
							theGame.damageMgr.ProcessAction( damage_action );
							delete damage_action;
							
							if( !target.IsAlive() )
							{
								effect_expl = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.explosions, true, target );
								effect_expl.SoundEvent("magic_man_fx_lightning");
								effect_expl.PlayEffect( 'mutation_2_quen' );
								effect_expl.DestroyAfter(5);
							}
						}
					}
				}
				
				break;
			default:		
				break;
		}
	}
	
		
	private entry function cast_spells_stream_oldgods()
	{
		var damage_action_stream				: W3DamageAction;
		var victims 							: array<CActor>;
		var victim								: CActor;
		var damage 								: float;
		var channelDmg 							: SAbilityAttributeValue;
		var i									: int;
		var castDir								: Vector;
		var targetPosition						: Vector;
		var position							: Vector;
		var slotMatrix 							: Matrix;
		var effectentity, effectsound1			: CEntity;
		var effect_expl                         : CEntity;
		var coll, normal 						: Vector;
		var lastpos 							: Vector;
		var lastpos2 							: Vector;
		var entities							: array<CGameplayEntity>;
		
		effectsound1 = theGame.CreateEntity( getQSSpawner().OldGodsSpells.energy_body_electricity, thePlayer.GetWorldPosition() );
		effectsound1.SoundEvent("amb_dyn_bob_electric_cage_fx_start");
		effectsound1.SoundEvent("amb_dyn_bob_electric_cage_fx_start");
		effectsound1.SoundEvent("amb_dyn_bob_electric_cage_fx_start");
		effectsound1.SoundEvent("amb_dyn_bob_electric_cage_fx_start");
		effectsound1.SoundEvent("magic_keira_hand_fx_electricity_loop_start");
		effectsound1.SoundEvent("sign_igni_charge_loop_play");
		effectsound1.CreateAttachment( GetMagicEffectLeft() );
		effectsound1.AddTag('spells_stream_collision_sound1');
		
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
			
				for (i=0; i<entities.Size(); i+=1)			
				{
					if ( !parent.stream_hits.Contains( entities[i] ) && !entities[i].HasTag('spells_custom_projs') )
					{
						entities[i].OnAardHit( NULL );
						parent.stream_hits.PushBack( entities[i] );
					}
				}
			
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
								( (CNewNPC)victim ).DrainStamina(ESAT_FixedValue, 4 );
							}
							else 
							{
								( (CNewNPC)victim ).ProcessShieldDestruction();
							}
						}
						else
						{
							if ( parent.SpellsStreamEffectCalc( victim, theTimer.timeDelta, 0.5 ) ) 
							{ 
								damage_action_stream.AddEffectInfo( EET_Burning, 1 ); 
							}
						}
						
						if( RandF()<0.02 && victim && !victim.IsHuman() && !victim.IsAnimal() && victim != thePlayer )
						{	
							block_mon_abs( victim, RandRangeF( 8, 3) );
						}
						
						damage_action_stream.AddDamage( theGame.params.DAMAGE_NAME_SHOCK, sp_shock_dmg_mod() * damage * 0.5 );
						damage_action_stream.AddDamage( theGame.params.DAMAGE_NAME_FIRE, sp_fire_dmg_mod() *  damage * 0.5 );
						damage_action_stream.AddEffectInfo(EET_SpellsSlowDownAverage, 1 );
						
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
						
						if( !victim.IsAlive() )
						{
							effect_expl = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.explosions, true, victim );
							effect_expl.PlayEffect( 'mutation_2_quen' );
							effect_expl.SoundEvent("magic_man_fx_lightning");
							effect_expl.DestroyAfter(5);
						}
					}
				}
				
				if( theGame.GetWorld().SweepTest( position + castDir, targetPosition, 0.3, coll, normal, parent.collisions_stream ) )
				{
					lastpos = coll;
					theGame.GetEntityByTag( 'spells_stream_collision' ).PlayEffect('collision_fx');
				}
				else
				{
					theGame.GetEntityByTag( 'spells_stream_collision' ).StopAllEffects();
				}
				
				if ( !theGame.GetEntityByTag( 'spells_stream_collision' ) )
				{
					effectentity = theGame.CreateEntity( getQSSpawner().OldGodsSpells.old_gods_stream_collision, targetPosition, thePlayer.GetWorldRotation() );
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
	
		function block_mon_abs( actorVictim : CActor, duration : float )
		{
			var z 							: int;
			var abs 						: array<name>;
			var effect						: CEntity;
			var dm 							: CDefinitionsManagerAccessor;
		
			abs.Clear();
			actorVictim.GetCharacterStats().GetAbilities(abs, false);
			dm = theGame.GetDefinitionsManager();
			for( z=abs.Size()-1; z>=0; z-=1 )
			{
				if( !dm.AbilityHasTag(abs[z], theGame.params.TAG_MONSTER_SKILL) || actorVictim.IsAbilityBlocked(abs[z]) )
				{
					abs.EraseFast(z);
				}
			}
			if( abs.Size() > 0 ) 
			{
				for( z=abs.Size()-1; z>=0; z-=1 )
				{
					actorVictim.BlockAbility( abs[z], true, duration );
				}
				
				effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.mutation2_critical, true, actorVictim );
				effect.PlayEffect( 'critical_quen' );
				effect.DestroyAfter(5);
			}
		}
	
	private function cast_spells_sunspear()
	{
		var vector_attach 	: Vector;
		var sunspear 		: W3SunSpear;
	
		if ( parent.spell_name == 'sunspear' )
		{
			if ( parent.actor && parent.actor.IsAlive() && spells_checkAttitude( parent.actor ) )
			{
				targetPosition = parent.actor.GetBoneWorldPosition( spells_get_pelvis_name( parent.actor ) );
				targetPosition.Z += 0.3;
			
				parent.templatename = "dlc\magicspellsrev\data\entities\old_gods_sunspear.w2ent";

				vector_attach = Vector( -0.2, 0.07, 0.05 );

				sunspear = (W3SunSpear)theGame.CreateEntity( getQSSpawner().OldGodsSpells.old_gods_sunspear, thePlayer.GetWorldPosition() );
				sunspear.CreateAttachment( thePlayer, 'l_weapon', vector_attach );
				sunspear.AddTag( 'spells_custom_projs' );
				sunspear.AddTag( 'spells_from_sign' );
				sunspear.Init(thePlayer);
				sunspear.PlayEffect( 'fire_fx' );
				sunspear.PlayEffect( 'fire_fx2' );
				sunspear.BreakAttachment();
				sunspear.ShootProjectileAtPosition(0, 25, targetPosition );
				sunspear.DestroyAfter(10);

				effect_entity = (CEntity)theGame.CreateEntity( getQSSpawner().OldGodsSpells.old_gods_effects, thePlayer.GetWorldPosition() ) ;
				effect_entity.CreateAttachment( thePlayer, 'l_weapon', vector_attach );
				effect_entity.PlayEffect( 'old_gods_shot' );
				effect_entity.DestroyAfter(3);
				
				Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
				
				thePlayer.SetCombatIdleStance( 1.f );
			}
		}
	}
	
	event OnLeaveState( nextStateName : name )
	{
	}
}