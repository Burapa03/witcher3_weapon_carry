state RockWatcherSpells in W3MagicVigil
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
	var proj 											: W3SpellsStoneProj;
	var stoneEntityprojEffTemp 							: CEntityTemplate;		
	var stoneEntityprojTemp 	                        : CEntityTemplate;
	var stonesArr										: array<W3SpellsStoneProj>;
	var shootingStonesProc								: bool;
	
	event OnEnterState( prevStateName : name )
	{
		shootingStonesProc = false;
	
		if ( !theSound.SoundIsBankLoaded("monster_golem_dao.bnk") )
		{
			theSound.SoundLoadBank( "monster_golem_dao.bnk", false );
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
		
		if ( parent.spell_name == 'stone_projectile' )
		{
			cast_spells_axii_stoneentity();
		}
		else
		{
			golem_stone_precast();
		}
	}
	
	event OnCastSpellAnimation( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
	{
		if ( animEventName == 'cast_begin' )
		{	
		}
		else if ( animEventName == 'cast_throw' )
		{
			cast_spells_rockwatcher();
			thePlayer.RemoveCustomOrientationTarget( 'MagicSpells' );
		}
		else if ( animEventName == 'cast_end' )
		{
		}
	}
	
	private entry function golem_stone_precast()
	{
		var portal				: CEntity;
		var newPos				: Vector;
		
		if ( parent.spell_name == 'stone_golem' )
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
				
				portal = theGame.CreateEntity( getQSSpawner().RockWatcherSpells.portal_for_golems, position );
				portal.PlayEffect('teleport');
				portal.StopAllEffects();
				portal.DestroyAfter( 1.5 );
			}
		}
	}
	
	private function cast_spells_rockwatcher()
	{
		var stone_line 			: W3RockwatcherLine;
		var newPos				: Vector;
		var portal				: CEntity;
		var golem_npc 			: CNewNPC;
		var bonusAbilityName	: name;
		var pillar				: W3SpellsRockPillar;
	
		switch( parent.spell_name )
		{
			case 'stone_area':
				{
					thePlayer.SoundEvent("monster_golem_dao_cmb_swoosh_light");
				
					effect_entity = (CEntity)theGame.CreateEntity( getQSSpawner().RockWatcherSpells.rockwatcher_effects, thePlayer.GetWorldPosition() ) ;
					effect_entity.CreateAttachment( thePlayer, 'l_weapon' );
					effect_entity.PlayEffect( 'rockwatcher_circle' );
					effect_entity.StopEffect( 'rockwatcher_circle' );
					effect_entity.DestroyAfter(5);
				
					actors = thePlayer.GetNPCsAndPlayersInRange( 7, 100, , FLAG_OnlyAliveActors );
					for( i = 0; i < actors.Size(); i += 1 )
					{
						if ( spells_checkAttitude( actors[i] ) )
						{ 
							parent.templatename = "dlc\magicspellsrev\data\entities\rockwatcher_pillar.w2ent";
							
							pillar = (W3SpellsRockPillar)theGame.CreateEntity( getQSSpawner().RockWatcherSpells.rockwatcher_pillar, actors[i].PredictWorldPosition( 0.5 ), actors[i].GetWorldRotation() );
							pillar.PlayEffect('circle_stone');
							pillar.DestroyAfter(5);
						}
					}
					
					Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
					parent.GotoState( 'Vigil_Dreaming' );
				}

				break;
			case 'stone_golem':
				{
					parent.destroy_stone_golems();
					
					duration = 15;
					duration += duration * ( GetMagicVigil().get_magic_spellpower() * 0.5 );
					
					position.Z -= 1;
					
					main_effect = theGame.CreateEntity( getQSSpawner().RockWatcherSpells.dao, position, thePlayer.GetWorldRotation() );
					main_effect.AddTag( 'spells_stone_golem' );
					golem_npc = (CNewNPC)main_effect;
					golem_npc.AddTag( 'spells_stone_golem_npc' );
					golem_npc.SetAttitude( thePlayer, AIA_Friendly );
					
					bonusAbilityName = thePlayer.GetSkillAbilityName(S_Magic_s05);
					for(i=0; i<=3; i+=1)
					{
						golem_npc.AddAbility(bonusAbilityName, true);
					}
					parent.AddTimer( 'destroy_summoned_stone_golem', duration );
					parent.AddTimer( 'evaluate_targets_for_stone_golem', 0.3, true);
					
					Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
					
					parent.GotoState( 'Vigil_Dreaming' );
				}

				break;
			case 'stone_line':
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
					
					parent.templatename = "dlc\magicspellsrev\data\entities\rockwatcher_stoneline.w2ent";
					
			
					stone_line = (W3RockwatcherLine)theGame.CreateEntity( getQSSpawner().RockWatcherSpells.rockwatcher_stoneline, position, rotation );
					stone_line.AddTag( 'spells_custom_projs' );
					stone_line.Init(thePlayer);
					stone_line.ShootProjectileAtPosition(0,	15, targetPosition, 20 );
					stone_line.DestroyAfter(10);
					
					Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
					parent.GotoState( 'Vigil_Dreaming' );
				}
				
				break;
			default:		
				break;
		}
		
	}
	
	private entry function cast_spells_axii_stoneentity()
	{
		var settA				: SAnimatedComponentSlotAnimationSettings;
		var spawnPos			: Vector;
		var spawnPos2			: Vector;
	
		shootingStonesProc = true;
	
		if ( !theSound.SoundIsBankLoaded("fx_other.bnk") )
		{
			theSound.SoundLoadBank( "fx_other.bnk", false );
		}
	
		stonesArr.Clear();
	
		parent.RemoveTimer('safelock_reset_state');
	
		stoneEntityprojEffTemp 		= getQSSpawner().RockWatcherSpells.rockwatcher_effects;
		stoneEntityprojTemp 			= getQSSpawner().RockWatcherSpells.rockwatcher_stone_proj;
	
		Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );

		if ( parent.actor && parent.actor.IsAlive() && spells_checkAttitude( parent.actor ) )
		{
			parent.AddTimer('rotate_towards_target', 0.000001, true );
		}
		else
		{
			parent.AddTimer('rotate_towards_camera', 0.000001, true );
		}
	
		settA.blendIn = 0.5;
		settA.blendOut = 0.2;
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'utility_regeneration_edit', 'PLAYER_SLOT', settA );
		parent.set_is_in_custom_anim ( true );
		
		Sleep( 0.5 / thePlayer.GetAnimationTimeMultiplier() );
		
		parent.can_interrupt = true;
		register_cancel_input_spells();
		
		spawnPos = TraceFloor( thePlayer.GetWorldPosition() + thePlayer.GetWorldForward() * 1.3 );
		
		effect_entity = theGame.CreateEntity( stoneEntityprojEffTemp, spawnPos, thePlayer.GetWorldRotation() );
		effect_entity.PlayEffect('rockwatcher_stones_pre');
		effect_entity.StopAllEffectsAfter(0.5);
		//effect_entity.StopAllEffects();
		effect_entity.DestroyAfter(5);
		effect_entity.SoundEvent('fx_levitating_rock_loop_start');
		effect_entity.SoundEvent('fx_levitating_rock_loop_start');
		
		parent.RemoveTimer('rotate_towards_target');
		parent.RemoveTimer('rotate_towards_camera');
		
		Sleep( 0.2 / thePlayer.GetAnimationTimeMultiplier() );
		
		for( i = 0; i < 20; i += 1 )
		{
			spawnPos2	= spawnPos;
			//spawnPos2 	+= VecConeRand( thePlayer.GetHeading(), 90, -1.5, 1.5 );
			spawnPos2 	+= randomLeftRightVector_Spells( thePlayer, -0.7, 0.7 );
			spawnPos2 	+= thePlayer.GetWorldForward() * RandRangeF( 0.7, -0.3 );
		
			proj = (W3SpellsStoneProj)theGame.CreateEntity( stoneEntityprojTemp, TraceFloor( spawnPos2 ), thePlayer.GetWorldRotation() );
			proj.AddTag( 'spells_custom_projs' );
			proj.AddTag( 'spells_from_sign' );
			proj.PlayEffect('glow');
			proj.rise();
			proj.DestroyAfter(15);
			stonesArr.PushBack( proj );
		}
		
		Sleep( 1 / thePlayer.GetAnimationTimeMultiplier() );
		
		settA.blendIn = 0.2;
		settA.blendOut = 1;
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_ger_sword_axii_release_rp_spells', 'PLAYER_SLOT', settA );
		
		GetMagicVigil().findActorTarget();
		if ( parent.actor && parent.actor.IsAlive() && spells_checkAttitude( parent.actor ) )
		{
			parent.AddTimer('rotate_towards_target', 0.000001, true );
		}
		else
		{
			parent.AddTimer('rotate_towards_camera', 0.000001, true );
		}
		
		effect_entity.SoundEvent('fx_levitating_rock_loop_stop');
		
		Sleep( 0.2 / thePlayer.GetAnimationTimeMultiplier() );
		
		effect_entity.SoundEvent('fx_fire_geralt_fire_hit');
		effect_entity.SoundEvent('monster_golem_dao_cmb_swoosh_heavy');
		for( i = 0; i < stonesArr.Size(); i += 1 )
		{
			stonesArr[i].shoot();
		}
		
		shootingStonesProc = false;
		
		parent.RemoveTimer('rotate_towards_target');
		parent.RemoveTimer('rotate_towards_camera');
		
		Sleep( 0.4 / thePlayer.GetAnimationTimeMultiplier() );
		
		//theGame.witcherLog.AddMessage("end cast " );
	
		thePlayer.SetCombatIdleStance( 1.f );
		
		parent.GotoState( 'Vigil_Dreaming' );
	}
	
	event OnLeaveState( nextStateName : name )
	{
		var wasHit		: bool;
		
		if ( shootingStonesProc )
		{
			effect_entity.SoundEvent('fx_levitating_rock_loop_stop');
		
			wasHit = false;
			if ( nextStateName == 'Vigil_Nightmare' )
			{
				wasHit = true;
			}
			
			if ( stonesArr.Size() > 0 )
			{
				for( i = 0; i < stonesArr.Size(); i += 1 )
				{
					stonesArr[i].shootCancel( wasHit );
				}
			}
		}
	}
}