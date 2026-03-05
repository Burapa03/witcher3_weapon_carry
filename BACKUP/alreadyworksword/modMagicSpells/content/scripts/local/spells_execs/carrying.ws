state TomeOfCarrying in W3MagicVigil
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
	var seeker											: SpellsVigilSeeker;


	event OnEnterState( prevStateName : name )
	{
		if ( !theSound.SoundIsBankLoaded("magic_yennefer.bnk") )
		{
			theSound.SoundLoadBank( "magic_yennefer.bnk", true );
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
		
		if ( parent.spell_name == 'light_source_spell' )
		{
			light_source_spell_carry();
		}
	}
	
	event OnCastSpellAnimation( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
	{
		if ( animEventName == 'cast_begin' )
		{
		}
		else if ( animEventName == 'cast_throw' )
		{
			cast_spells_carrying();
		}
		else if ( animEventName == 'cast_end' )
		{
			cast_spell_voidbook();
			parent.GotoState( 'Vigil_Dreaming' );
		}
	}
	
	private entry function light_source_spell_carry()
	{
		var light 				: CarryingLightSource_Spells;
		var sleep0, sleep1	: float;
		
		sleep0 = 0.7;
		sleep1 = 1.0;
		
		parent.sett.blendIn = 0.5f;
		parent.sett.blendOut = 0.5f;
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_ger_idle_sign_cancel', 'PLAYER_SLOT', parent.sett );
		
		GetMagicVigil().set_is_in_custom_anim ( true );
		parent.can_interrupt = false;
		register_cancel_input_spells();
		
		Sleep( sleep0 / thePlayer.GetAnimationTimeMultiplier() );
		
		if ( !theGame.GetEntityByTag( 'magic_light_source_spells' ) )
		{
			light = (CarryingLightSource_Spells)theGame.CreateEntity( getQSSpawner().TomeOfCarrying.carrying_light_source, parent.GetWorldPosition(), );
			light.AddTag('magic_light_source_spells');
			light.PlayEffect('bell_light2');
			light.StopAllEffectsAfter(600);
			light.DestroyAfter(601);
		}
		else
		{
			theGame.GetEntityByTag( 'magic_light_source_spells' ).StopAllEffects();
			theGame.GetEntityByTag( 'magic_light_source_spells' ).DestroyAfter(3);
			theGame.GetEntityByTag( 'magic_light_source_spells' ).RemoveTag( 'magic_light_source_spells' );
		}
		
		Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
		
		parent.can_interrupt = true;
		
		Sleep( sleep1 / thePlayer.GetAnimationTimeMultiplier() );
		parent.GotoState( 'Vigil_Dreaming' );
	}
	
	private function cast_spells_carrying()
	{
		switch( parent.spell_name )
		{
			case 'carry_spell':
				{
					duration = 360;
					duration += duration * ( GetMagicVigil().get_magic_spellpower() );
					
					//theGame.witcherLog.AddMessage("DURATION  =  " + duration);
				
					CustomEffect.effectType = EET_CarrySpell;
					CustomEffect.creator = GetWitcherPlayer();
					CustomEffect.duration = duration;
					GetWitcherPlayer().AddEffectCustom( CustomEffect );
					
					thePlayer.PlayEffect('healing');
					GetWitcherPlayer().UpdateEncumbrance();
					
					Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
				}

				break;
			case 'spells_seeker':
				{
					duration = 1200;
					
					if ( thePlayer.HasBuff( EET_SeekerSpell ) )
					{
						thePlayer.RemoveBuff( EET_SeekerSpell );
					}
					CustomEffect.effectType = EET_SeekerSpell;
					CustomEffect.creator = GetWitcherPlayer();
					CustomEffect.duration = duration;
					GetWitcherPlayer().AddEffectCustom( CustomEffect );
					
					Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
				}

				break;
			default:		
				break;
		}
	}
	
	private function cast_spell_voidbook()
	{
		if ( parent.spell_name == 'void_book_spell' )
		{
			if ( !GetSpecialPowerPlaceSpells() && !thePlayer.IsInCombat() )
			{
				position = thePlayer.GetWorldPosition() + thePlayer.GetWorldForward() * 2.5;
				rotation = thePlayer.GetWorldRotation();
				rotation.Yaw -= 25;
				
				dummy = (SpellsSpecialPowerPlace)theGame.CreateEntity( getQSSpawner().TomeOfCarrying.special_power_place, TraceFloor(position), rotation );
				dummy.AddTag('special_place_of_power_spells');
				
				Spells_drain_stamina( parent.stamina_cost, parent.stamina_delay, parent.signskill );
			}
			else
			{
				thePlayer.SoundEvent("gui_no_stamina");
			}
		}
	}
	
	event OnLeaveState( nextStateName : name )
	{
	}
}


statemachine class SpellsVigilSeeker extends CGameplayEntity
{
	event OnSpawned( spawnData : SEntitySpawnData )
	{
		CreateAttachment( thePlayer, 'quen_sphere' );
		
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + "SpellsVigilSeeker  " + "</font>"  );
		
		this.GotoState('Spells_vigil_seeker');
	}
}

state Spells_vigil_seeker in SpellsVigilSeeker
{
	var pos, itemPos, cameraPos										: Vector;
	var shown														: bool;
	var dummy2														: CEntity;
	var ents														: array< CEntity/*CGameplayEntity*/ >;
	var i, X, Y														: int;
	var effect 														: CEntity;
	var items_clues													: array<SpellsItemsClues>;
	var tmpVars														: SpellsItemsClues;		
	var firstVec,secondVec											: Vector;
	var distance													: float;
	var template													: CEntityTemplate;


	event OnEnterState( prevStateName : name )
	{
		shown = false;
		process_seeking();
	}
	
	private entry function process_seeking()
	{
		
		template = (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\carrying_items_clue.w2ent", true);
	
		while( true )
		{
			if ( theGame.IsFocusModeActive() )
			{
				if ( !shown )
				{
					items_clues.Clear();
				
					theGame.GetEntitiesByTag('spells_following_clue', ents );
					if ( ents.Size() >0 )
					{
						shown = true;
					
						for( i=0; i<ents.Size(); i+=1 )
						{
							pos = ents[i].GetWorldPosition();
							
							effect = theGame.CreateEntity( template, pos );
							effect.PlayEffect('clue');
							
							tmpVars.source = ents[i];
							tmpVars.effect = effect;
							
							items_clues.PushBack( tmpVars );
							
						}
					}
				}
			}
			else
			{
				if ( shown )
				{	
					for( i=0; i<items_clues.Size(); i+=1 )
					{
						items_clues[i].effect.StopAllEffectsAfter(0.1);
						items_clues[i].effect.DestroyAfter(3);
					}
				
					Sleep(1);
				
					items_clues.Clear();
					ents.Clear();
					shown = false;
				}
			}
			
			if ( items_clues.Size()>0 )
			{
				spells_teleport_clues();
			}
			
			Sleep( 0.01 );
		}
	}
	
	function spells_teleport_clues()
	{
		for( i=0; i<items_clues.Size(); i+=1 )
		{
			cameraPos = theCamera.GetCameraPosition();
			itemPos = items_clues[i].source.GetWorldPosition();
			distance = VecDistance( cameraPos, itemPos );
			
			pos = itemPos;
			
			theCamera.WorldVectorToViewCoords( itemPos, X, Y );
			
			if ( distance > 5 && X != -1 && Y != -1 )
			{
				theCamera.ViewCoordsToWorldVector( X, Y, firstVec, secondVec );
				
				pos = firstVec;
				pos += secondVec*5;
			}
			
			items_clues[i].effect.Teleport( pos );
		}
	}
}

function disttext( entity : CEntity, value : string, id : int )
{
	var hud : CR4ScriptedHud;
	var module : CR4HudModuleOneliners;

	if ( entity )
	{
		hud = (CR4ScriptedHud)theGame.GetHud();
		module = (CR4HudModuleOneliners)hud.GetHudModule("OnelinersModule");
		module.OnCreateOneliner( entity, value, id );
	}
}


statemachine class CarryingLightSource_Spells extends CEntity
{
	event OnSpawned( spawnData : SEntitySpawnData )
	{
		GotoState('CarryingLightSource_Spells_State');
	}
}

state CarryingLightSource_Spells_State in CarryingLightSource_Spells
{
	var itemPos, cameraPos									: Vector;
	var shown														: bool;
	var ents														: array< CEntity/*CGameplayEntity*/ >;
	var i, X, Y													: int;
	var effect 													: CEntity;
	var items_clues												: array<SpellsItemsClues>;
	var tmpVars													: SpellsItemsClues;		
	var firstVec,secondVec										: Vector;
	var distance													: float;
	
		var dummy														: CEntity;
		var targetPos													: Vector;
		var dummyPos													: Vector;
	
	event OnEnterState( prevStateName : name )
	{
		process_CarryingLightSource();
	}
	
	private entry function process_CarryingLightSource()
	{
		
		var verticalOscillationRange									: SRangeF;
		var currentVerticalOscillation								: float;
		var VerticalOscillation										: float;
		var verticalOscillationSpeed									: float;
		
		var	normalOscillationSpeed									: float;
		var currentOscillation										: float;
		var normalOscillation											: float;
		var normalOscillationRange									: SRangeF;
		
		var	normalOscillationSpeed2									: float;
		var currentOscillation2										: float;
		var normalOscillation2										: float;
		var normalOscillationRange2									: SRangeF;
		
		var finalPos													: Vector;
		var outPos, outNorm											: Vector;
		var currentPos													: Vector;
		var direction													: Vector;
		
		var collisionGroups											: array<name>;
		
		var exp, alpha													: float;
		var traceRes													: bool;
		
		var mat														: name;
		var component													: CComponent;
		
		var water														: float;
		
		var startPos, endPos											: Vector;
		var forward													: float;
		
		var lockPosition												: bool;
		
		collisionGroups.Clear();
		collisionGroups.PushBack('Static');
		collisionGroups.PushBack('Debris');
		collisionGroups.PushBack('Destructible');
		collisionGroups.PushBack('Terrain');
		collisionGroups.PushBack('ClothCollider');
		collisionGroups.PushBack('Foliage');
		collisionGroups.PushBack('Door');
		collisionGroups.PushBack('Corpse');
		collisionGroups.PushBack('Fence');
		collisionGroups.PushBack('Boat');
		collisionGroups.PushBack('Platforms');
		collisionGroups.PushBack('Water');
		collisionGroups.PushBack('Character');
		collisionGroups.PushBack('Ragdoll');
		collisionGroups.PushBack('RigidBody');
	
		dummy = theGame.CreateEntity( getQSSpawner().CommonSpells.dummy_light_ent, thePlayer.GetWorldPosition() );
		dummy.CreateAttachment( thePlayer, 'head', Vector( -0.35, -0.05, 0.3 ), EulerAngles( 0, 0, 0 ) );
		
		parent.CreateAttachment( dummy );
		parent.BreakAttachment();
		
		verticalOscillationRange.min 	= -0.3;
		verticalOscillationRange.max 	= 0.3;
		verticalOscillationSpeed			= 0.2;
		
		normalOscillationRange.min 		= -0.3;
		normalOscillationRange.max 		= 0.3;
		normalOscillationSpeed			= 0.3;
		
		normalOscillationRange2.min 		= -0.3;
		normalOscillationRange2.max 		= 0.5;
		normalOscillationSpeed2			= 0.3;
		
		if( RandF() > 0.5f)	
		{
			VerticalOscillation = verticalOscillationRange.max;
		}
		else 
		{
			VerticalOscillation = verticalOscillationRange.min;
		}
		
		if ( RandF() > 0.5f)
		{
			normalOscillation = normalOscillationRange.max;
		}
		else 
		{
			normalOscillation = normalOscillationRange.min;
		}
		
		if ( RandF() > 0.5f)
		{
			normalOscillation2 = normalOscillationRange2.max;
		}
		else 
		{
			normalOscillation2 = normalOscillationRange2.min;
		}
		
		while( true )
		{
			/*
			if ( thePlayer.IsDiving() )
			{
				cancel();
			}
			*/
		
			currentPos 		= parent.GetWorldPosition();
			dummyPos			= dummy.GetWorldPosition();
			
			if ( theInput.IsActionJustPressed( 'CameraLock' ) )
			{
				if ( !lockPosition )
				{
					if ( !thePlayer.IsInCombat() )
					{
						lockPosition = true;
						//targetPos = currentPos;
					}
				}
				else
				{
					lockPosition = false;
				}
			}
			
			if ( !lockPosition )
			{
				if ( theGame.IsFocusModeActive() )
				{	
					/*
					verticalOscillationRange.min 	= -1;
					verticalOscillationRange.max 	= 1;
					verticalOscillationSpeed			= 1;
					
					normalOscillationRange.min 		= -1;
					normalOscillationRange.max 		= 1;
					normalOscillationSpeed			= 1;
					*/
					
					//direction			= theCamera.GetCameraDirection();
					//targetPos 			= dummyPos + direction * 10;

					Stealth_StartEndTracePos_SpellsCopy( startPos, endPos );
					targetPos = endPos;
					
					alpha 	= 0.3;
					exp		= 3;
				}
				else
				{
					/*
					verticalOscillationRange.min 	= -0.3;
					verticalOscillationRange.max 	= 0.3;
					verticalOscillationSpeed			= 0.2;
					
					normalOscillationRange.min 		= -0.3;
					normalOscillationRange.max 		= 0.3;
					normalOscillationSpeed			= 0.3;
					*/
					
					
					targetPos = dummyPos;
					
					if ( theInput.GetActionValue('GI_AxisLeftY') !=0 || theInput.GetActionValue('GI_AxisLeftX') !=0 )
					{
						if ( thePlayer.GetIsSprinting() )
						{
							forward = -1;
						}
						else if ( thePlayer.GetIsRunning() )
						{
							forward = -2;
						}
						else
						{
							forward = -2.5;
						}
						
						if( thePlayer.IsUsingHorse() )
						{
							forward = -1;
						}
						
						if( thePlayer.IsUsingBoat() )
						{
							forward = 3;
						}
						//forward = -1;
					
						Stealth_StartEndTracePos_SpellsCopy_2( endPos, forward );
						endPos.Z	= targetPos.Z;
						targetPos	= endPos;
						
						//targetPos = targetPos + theCamera.GetCameraForward() * forward;
					}
					
					/*
					if ( theInput.GetActionValue('GI_AxisLeftY') !=0 || theInput.GetActionValue('GI_AxisLeftX') !=0 )
					{
						alpha 	= 0.2;
						exp		= 0.5;
					}
					else
					{
						alpha 	= 0.2;
						exp		= 1.5;
					}
					*/
					
					/*
					alpha 		= 0.2;
					distance 	= VecDistance( dummyPos, currentPos );
					exp			= ClampF( exp, 1.5, distance );
					*/
					/*
					if ( VecDistanceSquared( dummyPos, currentPos ) > 2*2 )
					{
						exp		= 2;
					}
					else
					{
						exp		= 1.5;
					}
					*/
					
					alpha 	= 0.2;
					exp		= 1.5;
				}
			
				if( verticalOscillationRange.min != verticalOscillationRange.max )
				{
					if( ( currentVerticalOscillation / VerticalOscillation ) > 0 && AbsF( AbsF( currentVerticalOscillation ) - AbsF( VerticalOscillation ) ) < 0.1f )
					{
						if( VerticalOscillation == verticalOscillationRange.min )
						{
							VerticalOscillation = verticalOscillationRange.max;
						}
						else
						{
							VerticalOscillation = verticalOscillationRange.min;
						}
					}
					currentVerticalOscillation = InterpConstTo_F( currentVerticalOscillation, VerticalOscillation, theTimer.timeDelta, verticalOscillationSpeed );
				}
				targetPos.Z		= targetPos.Z + currentVerticalOscillation;
				
				if( normalOscillationRange.min != normalOscillationRange.max )
				{
					if( ( currentOscillation / normalOscillation ) > 0 && AbsF( AbsF( currentOscillation ) - AbsF( normalOscillation ) ) < 0.1f )
					{
						if( normalOscillation == normalOscillationRange.min )
						{
							normalOscillation = normalOscillationRange.max;
						}
						else
						{
							normalOscillation = normalOscillationRange.min;
						}
					}
					currentOscillation = InterpConstTo_F(  currentOscillation, normalOscillation, theTimer.timeDelta, normalOscillationSpeed );
				}
				targetPos 			= targetPos + thePlayer.GetWorldRight() * currentOscillation;
				
				if( normalOscillationRange2.min != normalOscillationRange2.max )
				{
					if( ( currentOscillation2 / normalOscillation2 ) > 0 && AbsF( AbsF( currentOscillation2 ) - AbsF( normalOscillation2 ) ) < 0.1f )
					{
						if( normalOscillation2 == normalOscillationRange2.min )
						{
							normalOscillation2 = normalOscillationRange2.max;
						}
						else
						{
							normalOscillation2 = normalOscillationRange2.min;
						}
					}
					currentOscillation2 = InterpConstTo_F(  currentOscillation2, normalOscillation2, theTimer.timeDelta, normalOscillationSpeed2 );
				}
				targetPos 			= targetPos + thePlayer.GetWorldForward() * currentOscillation2;
				
				if ( theGame.IsFocusModeActive() )
				{	
					traceRes = theGame.GetWorld().StaticTraceWithAdditionalInfo( startPos, targetPos, outPos, outNorm, mat, component, collisionGroups );
					if ( traceRes && (CActor)component.GetEntity() != thePlayer )
					{
						targetPos = outPos + outNorm*0.2;
						//targetPos = outPos - direction*0.1;
					}
					
					/*
					if ( theGame.GetWorld().SweepTest( startPos, targetPos, 0.05, outPos, outNorm, collisionGroups ) )
					{
						//targetPos = outPos - direction*0.1;
						targetPos = outPos + outNorm;
					}
					*/
					
					if ( theGame.GetWorld().SweepTest( currentPos, targetPos, 0.05, outPos, outNorm, collisionGroups ) )
					{
						targetPos = startPos + Vector( 0, 0, 1 );
						//targetPos = dummyPos + Vector( 0, 0, 0.5 );
					}
				}
				else
				{
					if ( theGame.GetWorld().SweepTest( currentPos, targetPos, 0.05, outPos, outNorm, collisionGroups ) )
					{
						//targetPos = startPos + Vector( 0, 0, 1 );
						targetPos = dummyPos + Vector( 0, 0, 0.5 );
					}
				}
				
				
				water = theGame.GetWorld().GetWaterLevel( targetPos, true );
				water += 0.3;
				if ( water > targetPos.Z )
				{
					targetPos.Z = water;
				}
				
				finalPos 			= InterpEaseIn_V( currentPos, targetPos, alpha, exp );
				
				parent.Teleport( finalPos );
			}
			
			Sleep( theTimer.timeDelta );
		}
	}
	
	function Stealth_StartEndTracePos_SpellsCopy( out startV, endV : Vector )
	{
		var camToPlayerVector				: Vector;
		var camToPlayerAngleDiff			: float;
		var camToPlayerAdjacentDist			: float;
		var camHeading						: float;
		
		camHeading = VecHeading( theCamera.GetCameraDirection() );
		camToPlayerVector = thePlayer.GetWorldPosition() - theCamera.GetCameraPosition();
		camToPlayerAngleDiff = AngleDistance( camHeading, VecHeading( camToPlayerVector ) );
		camToPlayerAdjacentDist = CosF( Deg2Rad ( camToPlayerAngleDiff ) ) * VecLength( camToPlayerVector );		
		startV = camToPlayerAdjacentDist * VecNormalize( theCamera.GetCameraDirection() ) +  theCamera.GetCameraPosition();	
		endV = VecNormalize( theCamera.GetCameraDirection() ) * 20 + startV;
	}
	
	function Stealth_StartEndTracePos_SpellsCopy_2( out endV : Vector, val : float )
	{
		var camToPlayerVector				: Vector;
		var camToPlayerAngleDiff			: float;
		var camToPlayerAdjacentDist		: float;
		var camHeading						: float;
		var startV							: Vector;
		
		camHeading = VecHeading( theCamera.GetCameraDirection() );
		camToPlayerVector = dummyPos - theCamera.GetCameraPosition();
		camToPlayerAngleDiff = AngleDistance( camHeading, VecHeading( camToPlayerVector ) );
		camToPlayerAdjacentDist = CosF( Deg2Rad ( camToPlayerAngleDiff ) ) * VecLength( camToPlayerVector );		
		startV = camToPlayerAdjacentDist * VecNormalize( theCamera.GetCameraDirection() ) + dummyPos;	
		endV = VecNormalize( theCamera.GetCameraDirection() ) * val + startV;
	}
	
	private entry function cancel()
	{
		parent.StopAllEffects();
		parent.DestroyAfter(3);
	}
}

