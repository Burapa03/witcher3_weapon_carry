state ForestWitchSpells in W3MagicVigil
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
	
	event OnEnterState( prevStateName : name )
	{
		if ( !theSound.SoundIsBankLoaded("magic_yennefer.bnk") )
		{
			theSound.SoundLoadBank( "magic_yennefer.bnk", false );
		}
		if ( !theSound.SoundIsBankLoaded("monster_archespor_bulb.bnk") )
		{
			theSound.SoundLoadBank( "monster_archespor_bulb.bnk", true );
		}
		if ( !theSound.SoundIsBankLoaded("monster_lessun.bnk") )
		{
			theSound.SoundLoadBank( "monster_lessun.bnk", true );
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
		
		panther_witch_precast();
	}
	
	event OnCastSpellAnimation( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
	{
		if ( animEventName == 'cast_begin' )
		{	
		}
		else if ( animEventName == 'cast_throw' )
		{
			cast_spells_witch();
			thePlayer.RemoveCustomOrientationTarget( 'MagicSpells' );
		}
		else if ( animEventName == 'cast_end' )
		{
			//cast_spells_axii_witch();
			//parent.GotoState( 'Vigil_Dreaming' );
		}
	}
	
	private entry function panther_witch_precast()
	{
		var portal				: CEntity;
		var newPos				: Vector;
		
		if ( parent.spell_name == 'black_panther' )
		{
			position = thePlayer.GetWorldPosition() + thePlayer.GetWorldForward() * 2.5;
			position = find_position_spells( position );	
			if( !theGame.GetWorld().NavigationFindSafeSpot( position, 1, 1, newPos ) )
			{
				theGame.GetGuiManager().ShowNotification( GetLocStringByKeyExt( "menu_cannot_perform_action_here" ),, true );
				parent.GotoState( 'Vigil_Dreaming' );
			}
			else
			{
				Sleep(0.3 / thePlayer.GetAnimationTimeMultiplier() );
				//position.Z += 2;
				
				portal = theGame.CreateEntity( getQSSpawner().ForestWitchSpells.portal_for_golems, position );
				portal.PlayEffect('teleport');
				portal.StopAllEffects();
				portal.DestroyAfter( 1.5 );
			}
		}
	}
	
	private function cast_spells_witch()
	{
		var golem_npc 			: CNewNPC;
		var bonusAbilityName	: name;
		var roots				: CEntity;
		var root 				: W3WitchRoot;
	
		switch( parent.spell_name )
		{
			case 'black_panther':
				{
					parent.destroy_panthers();
					
					duration = 15;
					duration += duration * ( GetMagicVigil().get_magic_spellpower() * 0.5 );
					
					//position.Z -= 1;
					
					main_effect = theGame.CreateEntity( getQSSpawner().ForestWitchSpells.panther, position, thePlayer.GetWorldRotation() );
					main_effect.AddTag( 'spells_panther' );
					golem_npc = (CNewNPC)main_effect;
					golem_npc.AddTag( 'spells_panther_npc' );
					golem_npc.SetAttitude( thePlayer, AIA_Friendly );
					
					bonusAbilityName = thePlayer.GetSkillAbilityName(S_Magic_s05);
					for(i=0; i<=3; i+=1)
					{
						golem_npc.AddAbility(bonusAbilityName, true);
					}
					parent.AddTimer( 'destroy_summoned_panther', duration );
					parent.AddTimer( 'evaluate_targets_for_panther', 0.3, true);
					
					Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
					
					parent.GotoState( 'Vigil_Dreaming' );
				}

				break;
			case 'rootstrain':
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
					
					parent.templatename = "dlc\magicspellsrev\data\entities\forest_witch_cone.w2ent";
					
					main_effect = (CEntity)theGame.CreateEntity( getQSSpawner().ForestWitchSpells.forest_witch_cone, position, rotation );
					main_effect.PlayEffect('cone_lv3'); 
					main_effect.DestroyAfter(10);
					
					actors = thePlayer.GetNPCsAndPlayersInCone( 9, VecHeading( castDir ), 60, 100, ,  FLAG_OnlyAliveActors);
					for (i=0; i<actors.Size(); i+=1)	
					{
						if ( spells_checkAttitude( actors[i] ) )
						{
							CustomEffect.effectType = EET_Rootstrain;
							CustomEffect.creator = thePlayer;
							CustomEffect.sourceName = thePlayer.GetName();
							CustomEffect.duration = GetMagicVigil().get_magic_spellpower() * 5;
							actors[i].AddEffectCustom(CustomEffect);
						}
						//theGame.witcherLog.AddMessage("duration " + (string)( GetMagicVigil().get_magic_spellpower() * 5 ) );
					}
				
					thePlayer.SoundEvent("magic_yennefer_q310_spell_03");
		
					Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
					
					parent.GotoState( 'Vigil_Dreaming' );
				}
				
				break;
			case 'witch_root':
				{
					vector_attach = Vector( 0, 0, 0 );
				
					targetPosition 	= TraceFloor( thePlayer.GetWorldPosition() + thePlayer.GetWorldForward() );
					
					parent.templatename = "dlc\magicspellsrev\data\entities\forest_witch_root.w2ent";
					root = (W3WitchRoot)theGame.CreateEntity( getQSSpawner().ForestWitchSpells.forest_witch_root, targetPosition, thePlayer.GetWorldRotation() );
					
					if ( parent.actor && parent.actor.GetDistanceFromGround( 2 ) < 1.5f && parent.actor.IsAlive() && spells_checkAttitude( parent.actor ) )
					{
					
					}
					else
					{
						vector_attach 	= targetPosition + thePlayer.GetWorldForward() * 10;
					}
					
					thePlayer.SoundEvent("monster_lessun_attack_roots_spawn");
					
					root.setTarget( parent.actor, find_position_spells( vector_attach ) );
					
					Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
					
					thePlayer.SetCombatIdleStance( 1.f );

					parent.GotoState( 'Vigil_Dreaming' );
				}
				
				break;
			default:		
				break;
		}
		
	}
	
	private function cast_spells_axii_witch()
	{
	
		if ( parent.spell_name == 'witch_root' )
		{
		}
	}
	
	event OnLeaveState( nextStateName : name )
	{
	}
}