state GraveWardenSpells in W3MagicVigil
{
	var damage_action			 						: W3DamageAction;
	var damage_value									: float;
	var actors 											: array<CActor>;
	var i												: int;
	var main_effect, effect_entity, effect_entity2		: CEntity;
	var target											: CActor; 
	var entities 										: array<CGameplayEntity>; 
	var position 										: Vector;
	var rotation 										: EulerAngles;
	var slotMatrix 										: Matrix;
	var energy_area   									: GraveWardenVeil;
	var ents_destroy									: array< CEntity >;
	var duration										: float;
	var CustomEffect, CustomEffect1						: SCustomEffectParams;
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
	var monstCategory 									: EMonsterCategory;

	event OnEnterState( prevStateName : name )
	{
		if ( !theSound.SoundIsBankLoaded("qu_nml_108.bnk") )
		{
			theSound.SoundLoadBank( "qu_nml_108.bnk", false );
		}
		if ( !theSound.SoundIsBankLoaded("magic_keira.bnk") )
		{
			theSound.SoundLoadBank( "magic_keira.bnk", false );
		}
		if ( !theSound.SoundIsBankLoaded("qu_item_demonic_saddle.bnk") )
		{
			theSound.SoundLoadBank( "qu_item_demonic_saddle.bnk", false );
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
		
		cast_exile_spell_check();
	}
	
	event OnCastSpellAnimation( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
	{
		if ( animEventName == 'cast_begin' )
		{
		}
		else if ( animEventName == 'cast_throw' )
		{
			cast_spells_grave();
			thePlayer.RemoveCustomOrientationTarget( 'MagicSpells' );
		}
		else if ( animEventName == 'cast_end' )
		{
			cast_exile_spell();
			parent.GotoState( 'Vigil_Dreaming' );
		}
	}
	
	private function cast_spells_grave()
	{
		var monsterCategory 	: EMonsterCategory;
		var tmpName 			: name;
		var tmpBool 			: bool;
		
		switch( parent.spell_name )
		{
			case 'torn_veil':
				{
					theGame.GetEntitiesByTag('torn_veil_spells',ents_destroy);
					for( i=0; i<ents_destroy.Size(); i+=1 )
					{
						ents_destroy[i].AddTimer('destroy_energy_area',0.0f);
					} 	
						
					thePlayer.CalcEntitySlotMatrix('l_weapon', slotMatrix);
					position = MatrixGetTranslation(slotMatrix);
					rotation = thePlayer.GetWorldRotation();
					
					duration = 15;
					duration += duration * ( GetMagicVigil().get_magic_spellpower() * 0.5 );
					
					parent.templatename = "dlc\magicspellsrev\data\entities\grave_warden_veil.w2ent";
						
					energy_area = (GraveWardenVeil)theGame.CreateEntity( getQSSpawner().GraveWardenSpells.grave_warden_veil, TraceFloor( position ), rotation );
					energy_area.AddTimer('destroy_energy_area', duration );
					energy_area.AddTag('torn_veil_spells');
					energy_area.AddTag( 'spells_from_sign' );
					
					Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
				}

				break;
			case 'grave_flame':
				{
					thePlayer.CalcEntitySlotMatrix('l_weapon', slotMatrix);
					position = MatrixGetTranslation(slotMatrix);
					rotation = MatrixGetRotation(slotMatrix);
						
					rotation.Roll = ClampF(rotation.Roll,-100,10);
					
					parent.templatename = "dlc\magicspellsrev\data\entities\grave_warden.w2ent";
					
					main_effect = (CEntity)theGame.CreateEntity( getQSSpawner().GraveWardenSpells.grave_warden, position, rotation );
					main_effect.PlayEffect('grave_warden_cone');
					main_effect.DestroyAfter(10);
					
					actors = thePlayer.GetNPCsAndPlayersInCone(5, VecHeading(thePlayer.GetHeadingVector()), 80, 20, , FLAG_OnlyAliveActors);
					
					for( i = 0; i < actors.Size(); i += 1 )
					{
						target = (CActor)actors[i];
						
						if ( spells_checkAttitude( target ) )
						{
							damage_value = get_damage_value_for_cone( target, GetMagicVigil().get_magic_spellpower() );
							
							theGame.GetMonsterParamsForActor( target, monsterCategory, tmpName, tmpBool, tmpBool, tmpBool);
							if ( monsterCategory == MC_Specter || monsterCategory == MC_Vampire || monsterCategory == MC_Cursed  )
							{
								damage_value *= 1.15;
							}
							
							damage_action =  new W3DamageAction in this;
							damage_action.Initialize(thePlayer,target,this,thePlayer.GetName()+"_sign",EHRT_None,CPS_Undefined,false, false, true, false );
							damage_action.SetProcessBuffsIfNoDamage(true);
							damage_action.SetHitEffect('igni_cone_hit', false, false);
							damage_action.SetHitEffect('igni_cone_hit', true, false);
							damage_action.SetHitReactionType(EHRT_Igni, false);
							damage_action.SetHitAnimationPlayType(EAHA_Default);
							
							damage_action.AddDamage( theGame.params.DAMAGE_NAME_FIRE, sp_fire_dmg_mod() * damage_value * 0.35 );
							damage_action.AddDamage( theGame.params.DAMAGE_NAME_ELEMENTAL, sp_elem_dmg_mod() * damage_value * 0.35 );
							damage_action.AddDamage( theGame.params.DAMAGE_NAME_POISON, sp_pois_dmg_mod() * damage_value * 0.35 );
							
							if ( RandF() <= 0.33 )
							{
								damage_action.AddEffectInfo( EET_SpellsSlowDownAverage, MaxF( 3, MinF( 8, GetMagicVigil().get_magic_spellpower() *3 ) ) );
							}
							if ( RandF() <= 0.20 )
							{
								damage_action.AddEffectInfo( EET_Burning, 1.5);
							}
							if ( RandF() <= 0.20 )
							{
								damage_action.AddEffectInfo( EET_Poison, 3);
							}
							
							effect_entity = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().GraveWardenSpells.grave_warden, true, target );
							effect_entity.PlayEffect( 'flame_short' );
							effect_entity.DestroyAfter(5);
							
							if ( spells_can_dismember( target ) )
							{
								damage_action.SetForceExplosionDismemberment();
							}
							
							theGame.damageMgr.ProcessAction( damage_action );
							delete damage_action;
						}
					}
					
					Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
				}

				break;
			case 'abyss_watcher':
				{
					CustomEffect.effectType = EET_Abysswatcher;
					CustomEffect.creator = GetWitcherPlayer();
					CustomEffect.duration = CalculateAttributeValue( GetWitcherPlayer().GetSkillAttributeValue( parent.signskill, 'shield_duration', true, true) );
					GetWitcherPlayer().AddEffectCustom( CustomEffect );
					
					CustomEffect1.effectType = EET_WeakeningAura;
					CustomEffect1.creator = GetWitcherPlayer();
					CustomEffect1.duration = CalculateAttributeValue( GetWitcherPlayer().GetSkillAttributeValue( parent.signskill, 'shield_duration', true, true) );
					GetWitcherPlayer().AddEffectCustom( CustomEffect1 );
					
					Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
				}
				
				break;
			default:		
				break;
		}
	}
	
	
	private function cast_exile_spell_check()
	{
		var tmpName 										: name;
		var tmpBool 										: bool;
	
		if ( parent.spell_name == 'exile' )
		{
			if ( parent.actor && parent.actor.IsAlive() && spells_checkAttitude( parent.actor )
				&& VecDistance(thePlayer.GetWorldPosition(), parent.actor.GetWorldPosition()) <= 5 )
			{
				theGame.GetMonsterParamsForActor( parent.actor, monstCategory, tmpName, tmpBool, tmpBool, tmpBool );
				if ( monstCategory == MC_Specter || monstCategory == MC_Vampire || monstCategory == MC_Cursed  )
				{
					if ( !theSound.SoundIsBankLoaded("ep2_mutations_02.bnk") )
					{
						theSound.SoundLoadBank( "ep2_mutations_02.bnk", true );
					}
				}
				else
				{
					thePlayer.SetBehaviorVariable( 'bStopSign', 1.f );
					thePlayer.SetBehaviorVariable( 'axiiResisted', 1.f );
					
					parent.GotoState( 'Vigil_Dreaming' );
				}
			}
			else
			{
				thePlayer.SetBehaviorVariable( 'bStopSign', 1.f );
				thePlayer.SetBehaviorVariable( 'axiiResisted', 1.f );
				
				parent.GotoState( 'Vigil_Dreaming' );
			}
		}
	}
	private entry function cast_exile_spell()
	{
		if ( parent.spell_name == 'exile' )
		{
			
			effect_entity = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().GraveWardenSpells.grave_warden, true, parent.actor );
			effect_entity.DestroyAfter(5.0);
			effect_entity.SoundEvent("sign_igni_charge_begin");
			
			//theGame.witcherLog.AddMessage("DURAION  =  " + duration );
			
			//theGame.witcherLog.AddMessage("<font size=\"40\">" + "Actor Health = " + parent.actor.GetMaxHealth() + "</font>"  );
			
			damage_value = MaxF( parent.actor.GetMaxHealth()*0.10, parent.actor.GetMaxHealth() * GetMagicVigil().get_magic_spellpower() * 0.05 );
			damage_value = ClampF ( damage_value, parent.actor.GetMaxHealth()*0.05, parent.actor.GetMaxHealth()*0.20 );
			
			//theGame.witcherLog.AddMessage("<font size=\"40\">" + "Damage = " + damage_value + "</font>"  );
			
			damage_value += damage_value * get_overall_mult();
			
			
			if ( theGame.GetInGameConfigWrapper().GetVarValue('magic_spells', 'spells_rand_dmg') )
			{
				damage_value *= RandRangeF(1.1, 0.9);
			}
			
			damage_action = new W3DamageAction in this;
			damage_action.Initialize(thePlayer,parent.actor,this,thePlayer.GetName()+"_sign",EHRT_None,CPS_Undefined,false, false, true, false );
			damage_action.SetProcessBuffsIfNoDamage(true);
			damage_action.SetHitEffect('');
			damage_action.SetHitEffect('', true );
			damage_action.SetHitEffect('', false, true);
			damage_action.SetHitEffect('', true, true);
			
			if ( monstCategory == MC_Specter && check_for_casual_npc_spells( ((CNewNPC) parent.actor) ) && RandF() <= 0.30 )
			{
				parent.actor.AddEffectDefault( EET_Ragdoll, thePlayer );
			
				//damage_action.AddDamage( theGame.params.DAMAGE_NAME_DIRECT, parent.actor.GetMaxHealth() );
				effect_entity.PlayEffect('exile_hit_gh');
				effect_entity.SoundEvent("ep2_mutations_02_critical_death");
				
				effect_entity.SoundEvent("monster_wraith_death_fx");
				effect_entity.SoundEvent("monster_wraith_death_fx");
				
				parent.wraith_instakill = parent.actor;
				parent.AddTimer('killWraithDelay_Spells', 1 );
			}
			else
			{
				damage_action.AddDamage( theGame.params.DAMAGE_NAME_DIRECT, sp_direct_dmg_mod() * damage_value );
				effect_entity.PlayEffect('exile_hit');
			}
			damage_action.AddEffectInfo( EET_Stagger ); 
			
			theGame.damageMgr.ProcessAction( damage_action );
			delete damage_action;
			
			/*
			if( !parent.actor.IsAlive() && check_for_casual_npc_spells( ((CNewNPC) parent.actor) ) )
			{
				parent.actor.SetVisibility( false );
			}
			*/
			
			Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
		}
	}
	
	event OnLeaveState( nextStateName : name )
	{
	}
}