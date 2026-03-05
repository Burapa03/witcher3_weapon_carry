state IceEntitySpells in W3MagicVigil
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
	var permafrost_trap   								: W3PermafrostTrap;
	var ents_destroy									: array< CEntity >;
	var duration										: float;
	var CustomEffect									: SCustomEffectParams;
	var castDir											: Vector;
	var targetPosition									: Vector;
	var icespear										: W3PermafrostSpear;
	var dummy											: CEntity;
	var dummy_proj                                      : W3PermafrostDummy;
	var vector_attach 									: Vector;
	var proj 											: W3IceentityBolt;
	var iceEntityprojTemp								: CEntityTemplate;
	var iceEntityprojEffTemp							: CEntityTemplate;
	var projArr											: array<W3IceentityBolt>;
	
	event OnEnterState( prevStateName : name )
	{
		if ( !theSound.SoundIsBankLoaded("magic_eredin.bnk") )
		{
			theSound.SoundLoadBank( "magic_eredin.bnk", false );
		}
		if ( !theSound.SoundIsBankLoaded("monster_golem_dao.bnk") )
		{
			theSound.SoundLoadBank( "monster_golem_dao.bnk", false );
		}
		if ( !theSound.SoundIsBankLoaded("monster_golem_ice.bnk") )
		{
			theSound.SoundLoadBank( "monster_golem_ice.bnk", false );
		}
		if ( !theSound.SoundIsBankLoaded("ep2_mutations_02.bnk") )
		{
			theSound.SoundLoadBank( "ep2_mutations_02.bnk", false );
		}
		if ( !theSound.SoundIsBankLoaded("ep2_mutations_09.bnk") )
		{
			theSound.SoundLoadBank( "ep2_mutations_09.bnk", false );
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
		
		if ( parent.spell_name == 'iceentity_projectile' )
		{
			cast_spells_axii_iceentity();
		}
		else
		{
			golem_ice_precast();
		}
	}
	
	event OnCastSpellAnimation( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
	{
		if ( animEventName == 'cast_begin' )
		{	
		}
		else if ( animEventName == 'cast_throw' )
		{
			cast_spells_iceentity();
			thePlayer.RemoveCustomOrientationTarget( 'MagicSpells' );
		}
		else if ( animEventName == 'cast_end' )
		{
		}
	}
	
	private entry function golem_ice_precast()
	{
		var portal				: CEntity;
		var newPos				: Vector;
		
		if ( parent.spell_name == 'ice_golem' )
		{
			position = thePlayer.GetWorldPosition() + thePlayer.GetWorldForward()*2.5;
			position = find_position_spells( position );	
			if( !theGame.GetWorld().NavigationFindSafeSpot( position, 1, 1, newPos ) )
			{
				theGame.GetGuiManager().ShowNotification( GetLocStringByKeyExt( "menu_cannot_perform_action_here" ),, true );
				parent.GotoState( 'Vigil_Dreaming' );
			}
			else
			{
				Sleep(0.3 / thePlayer.GetAnimationTimeMultiplier() );
				position.Z += 2;
				
				portal = theGame.CreateEntity( getQSSpawner().IceEntitySpells.portal_for_golems, position );
				portal.PlayEffect('teleport');
				portal.StopAllEffects();
				portal.DestroyAfter( 1.5 );
			}
		}
	}
	
	private function cast_spells_iceentity()
	{
		var ice_line 			: W3IceentityLine;
		var golem_npc 			: CNewNPC;
		var bonusAbilityName	: name;
		var pillar				: W3SpellsRockPillar;
	
		switch( parent.spell_name )
		{
			case 'ice_area':
				{
					thePlayer.SoundEvent("monster_golem_dao_cmb_swoosh_light");
				
					effect_entity = (CEntity)theGame.CreateEntity( getQSSpawner().IceEntitySpells.iceentity_effects, thePlayer.GetWorldPosition() );
					effect_entity.PlayEffect( 'iceentity_pillar_ground' );
					effect_entity.DestroyAfter(5);
				
					actors = thePlayer.GetNPCsAndPlayersInRange( 7, 100, , FLAG_OnlyAliveActors );
					for( i = 0; i < actors.Size(); i += 1 )
					{
						target = actors[i];
						
						if ( spells_checkAttitude( target ) )
						{
							effect_entity = (CEntity)theGame.CreateEntity( getQSSpawner().IceEntitySpells.iceentity_effects, target.PredictWorldPosition( 0.2 ), target.GetWorldRotation() );
							effect_entity.PlayEffect( 'iceentity_pillar' );
							effect_entity.SoundEvent("magic_eredin_frost_projectile");
							effect_entity.DestroyAfter(5);
							
							effect_entity = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().PermafrostSpells.permafrost_effects, true, target );
							effect_entity.PlayEffect( 'flame_from_cone' );
							effect_entity.DestroyAfter(5);
							
							theGame.GetSurfacePostFX().AddSurfacePostFXGroup( TraceFloor( target.PredictWorldPosition( 0.2 ) ), 0.5f, 3, 1.f, 3.f, 0);
							
							target.OnAardHit( NULL );
							
							damage_value = get_damage_value_for_cone_far( target, GetMagicVigil().get_magic_spellpower() );
							
							damage_action =  new W3DamageAction in this;
							damage_action.Initialize(thePlayer,target,this,thePlayer.GetName()+"_sign",EHRT_None,CPS_Undefined,false, false, true, false );
							damage_action.SetProcessBuffsIfNoDamage(true);
							damage_action.SetHitReactionType(EHRT_Heavy);
							damage_action.SetHitEffect('');
							damage_action.SetHitEffect('', true );
							damage_action.SetHitEffect('', false, true);
							damage_action.SetHitEffect('', true, true);
							damage_action.SetHitAnimationPlayType(EAHA_Default);
							
							damage_action.AddDamage( theGame.params.DAMAGE_NAME_FROST, sp_frost_dmg_mod() * damage_value );
							if( RandF() < 0.2 ) 
							{ 
								damage_action.AddEffectInfo( EET_Frozen, 3 ); 
							}
							else
							{
								//damage_action.AddEffectInfo( EET_Stagger );
								damage_action.AddEffectInfo( EET_SlowdownFrost, MaxF( 3, MinF( 8, GetMagicVigil().get_magic_spellpower()*3 ) ) );
							}
							
							if ( spells_can_dismember( target ) )
							{
								damage_action.SetForceExplosionDismemberment();
							}
							
							theGame.damageMgr.ProcessAction( damage_action );
							delete damage_action;
						}
					}
					
					Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
					parent.GotoState( 'Vigil_Dreaming' );
				}

				break;
			case 'ice_golem':
				{
					parent.destroy_ice_golems();
					
					duration = 15;
					duration += duration * ( GetMagicVigil().get_magic_spellpower() * 0.5 );
					
					position.Z -= 1;
					
					main_effect = theGame.CreateEntity( getQSSpawner().IceEntitySpells.ice_golem, position, thePlayer.GetWorldRotation() );
					main_effect.AddTag( 'spells_ice_golem' );
					golem_npc = (CNewNPC)main_effect;
					golem_npc.AddTag( 'spells_ice_golem_npc' );
					golem_npc.SetAttitude( thePlayer, AIA_Friendly );
					
					bonusAbilityName = thePlayer.GetSkillAbilityName(S_Magic_s05);
					for(i=0; i<=3; i+=1)
					{
						golem_npc.AddAbility(bonusAbilityName, true);
					}
					parent.AddTimer( 'destroy_summoned_ice_golem', duration );
					parent.AddTimer( 'evaluate_targets_for_ice_golem', 0.3, true);
					
					Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
					
					parent.GotoState( 'Vigil_Dreaming' );
				}

				break;
			case 'ice_line':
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
					
					parent.templatename = "dlc\magicspellsrev\data\entities\iceentity_iceline.w2ent";
					
			
					ice_line = (W3IceentityLine)theGame.CreateEntity( getQSSpawner().IceEntitySpells.iceentity_iceline, position, rotation );
					ice_line.AddTag( 'spells_custom_projs' );
					ice_line.Init(thePlayer);
					ice_line.ShootProjectileAtPosition(0,	15, targetPosition, 20 );
					ice_line.DestroyAfter(10);
					
					Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
					parent.GotoState( 'Vigil_Dreaming' );
				}
				
				break;
			default:		
				break;
		}
		
	}
	
	private entry function cast_spells_axii_iceentity()
	{
		var targetPositionF		: Vector;
		var angleDist			: float;
		var dist				: float;
		var preH				: float;
		var countdown			: float;
		var settA				: SAnimatedComponentSlotAnimationSettings;
	
		Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
	
		projArr.Clear();
		countdown = 0;
	
		if ( parent.actor && parent.actor.IsAlive() && spells_checkAttitude( parent.actor ) )
		{
			parent.AddTimer('rotate_towards_target', 0.0001, true );
		}
		else
		{
			parent.AddTimer('rotate_towards_camera', 0.0001, true );
		}
	
		settA.blendIn = 0.5;
		settA.blendOut = 1;
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_mage_cast_shield_02_addCSpells', 'PLAYER_SLOT', settA );
		parent.set_is_in_custom_anim ( true );
		
		thePlayer.PlayEffect('generic_spell_lh');
		thePlayer.StopEffect('generic_spell_lh');	
		
		
		Sleep( 0.5 / thePlayer.GetAnimationTimeMultiplier() );
	
		parent.can_interrupt = true;
		register_cancel_input_spells();
	
		iceEntityprojEffTemp 	= getQSSpawner().IceEntitySpells.iceentity_effects;
		iceEntityprojTemp 	= getQSSpawner().IceEntitySpells.iceentity_bolt;
	
		for( i = 0; i < 15; i += 1 )
		{
			SpawnEntity_Copy_Iceentity();
		
			countdown += 0.07;
			
			Sleep( 0.07 / thePlayer.GetAnimationTimeMultiplier() );
		}
		
		//thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', settA );
		
		thePlayer.SetCombatIdleStance( 1.f );
		
		parent.GotoState( 'Vigil_Dreaming' );
	}
	
	function SpawnEntity_Copy_Iceentity()
	{
		var spawnPos 	: Vector;
		var spawnPosF	: Vector;
		var spawnRot	: EulerAngles;
		var spawnRot2	: EulerAngles;
		var outV		: Vector;

		castDir		= thePlayer.GetHeadingVector();
		spawnRot2	= thePlayer.GetWorldRotation();
		
		spawnPosF = thePlayer.GetWorldPosition() + thePlayer.GetWorldForward();
		spawnPosF.Z += 1.5;
		spawnPosF += randomLeftRightVector_Spells( thePlayer, -1, 1 );
		spawnPosF.Z += RandRangeF( 1, -0.5 );
		
		effect_entity = (CEntity)theGame.CreateEntity( iceEntityprojEffTemp, spawnPosF, spawnRot2 ) ;
		effect_entity.PlayEffect( 'iceentity_shot2' );
		effect_entity.DestroyAfter(5);
		
		proj = (W3IceentityBolt)theGame.CreateEntity( iceEntityprojTemp, spawnPosF, spawnRot2 );
		proj.AddTag( 'spells_custom_projs' );
		proj.AddTag( 'spells_from_sign' );
		proj.Init(thePlayer);
		proj.shootProj( spawnPosF + castDir*20, parent.actor, 1 );
		projArr.PushBack( proj );
	}
	
	event OnLeaveState( nextStateName : name )
	{
	}
}