class W3EnergyDummy extends CProjectileTrajectory
{
	var fxEntity 						: CEntity;
	var comp 							: CEffectDummyComponent;
	var position 						: Vector;
	var position_0						: Vector;
	var position_1						: Vector;
	var outPosition						: Vector;
	var outNormal						: Vector;
	var position_init					: Vector;
	var i								: Int;
	var burn_ground						: CEntity;
	var temp							: string;
	var rotation 						: EulerAngles;
	var effect_name 					: name;
	var entities						: array<CGameplayEntity>;
	var entities_col					: array<CGameplayEntity>;
	var target 							: CActor;
	var targets 						: array<CActor>;
	var damage_action					: W3DamageAction;
	var damage_value					: float;
	var effect_entity					: CEntity;
	
	
	event OnSpawned( spawnData : SEntitySpawnData )
	{
	
		AddTimer('check_for_targets_energy_cone', 0.01, true );
	}
	
	
	timer function check_for_targets_energy_cone ( dt : float, optional id : int)
	{
		FindGameplayEntitiesInCone( entities, GetWorldPosition() + GetWorldForward() * 3, VecHeading( GetWorldForward() * -1 ), 180, 4, 100 );
		if ( entities.Size() >0 )
		{
			for( i = 0; i < entities.Size(); i += 1 )
			{
				if ( !entities_col.Contains( entities[i] ) && !entities[i].HasTag('spells_custom_projs') )
				{
					entities_col.PushBack( entities[i] );
					target = (CActor)entities[i];
					if ( target && target != thePlayer && spells_checkAttitude( target ) && target.IsAlive() )
					{
						damage_value = get_damage_value_for_cone_far( target, GetMagicVigil().get_magic_spellpower() );
						
						damage_action =  new W3DamageAction in this;
						damage_action.Initialize(thePlayer,target,this,thePlayer.GetName()+"_sign",EHRT_Heavy,CPS_Undefined,false, false, true, false );
						damage_action.SetProcessBuffsIfNoDamage(true);
						damage_action.SetCanPlayHitParticle(false);
						damage_action.SetHitAnimationPlayType(EAHA_Default);
						
						damage_action.AddDamage( theGame.params.DAMAGE_NAME_SHOCK, sp_shock_dmg_mod() * damage_value );
						
						effect_entity = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().EnergySpells.spells_energy_effects, true, target );
						effect_entity.PlayEffect( 'energy_hit_effect2' );
						effect_entity.DestroyAfter(5);
						
						if ( spells_can_dismember( target ) )
						{
							damage_action.SetForceExplosionDismemberment();
						}
						
						theGame.damageMgr.ProcessAction( damage_action );
						delete damage_action;
					}
				}
			}
		}
	}
	
	event OnRangeReached()
	{
		StopProjectile();
		RemoveTimer('check_for_targets_energy_cone');
	}
}

class W3MIgniGranade extends CProjectileTrajectory
{
	protected var collidedEntities2 : array<CGameplayEntity>;
	var dmg_action                  : W3DamageAction;
	var victimsand					: CNewNPC;	
	var entities,entities2,entities3: array< CGameplayEntity >;
	var i	 						: int;
	var lastCollisionFxPos 			: Vector;
	var spellpower 					: SAbilityAttributeValue;
	var damage						: Float;
	var effect_entity				: CEntity;
	var active 						: Bool;
	var victims						: array<CGameplayEntity>;
	var spellpower_final			: float;
	var comp						: CMeshComponent;
	var range						: float;
	
	event OnSpawned( spawnData : SEntitySpawnData )
	{
		comp = (CMeshComponent)this.GetComponentByClassName('CMeshComponent');
		comp.SetScale( Vector ( 0.f, 0.f, 0.f ) );
	}

	timer function play_eff(deltaTime : float, id : int) 
	{
		PlayEffect( 'fire_fx3' );
	}
	
    timer function destroy_fireentity_proj(deltaTime : float, id : int) 
	{
		SoundEvent("fx_fire_burning_body_strong_loop_end");
		SoundEvent("fx_fire_burning_strong_end");
		StopAllEffects();
		DestroyAfter(3);
	}
	
    timer function check_targets(deltaTime : float, id : int) 
	{
		entities2.Clear();
		FindGameplayEntitiesInRange( entities2, this, 0.2, 2, , FLAG_Attitude_Hostile+FLAG_OnlyAliveActors+FLAG_ExcludePlayer );
		if ( entities2.Size() > 0 ) 
		{
			to_destroy();
		}
	}
	
	event OnProjectileInit()
	{
		PlayEffect( 'fire_fx' );
		active = true;
		SoundEvent("fx_fire_burning_body_strong_loop");	
		SoundEvent("fx_fire_burning_body_strong_loop");	
		SoundEvent("fx_fire_burning_strong_begin");
		SoundEvent("fx_fire_burning_strong_begin");
		
		if ( HasTag('spells_from_sign') )
		{
			spellpower_final = GetMagicVigil().get_magic_spellpower();
			//theGame.witcherLog.AddMessage("SPELL POWER = " + (string)spellpower_final + "HAS TAG" + (string)HasTag('spells_from_sign') );
		}
		else
		{
			spellpower_final = get_spellpower_spells( true );
			//theGame.witcherLog.AddMessage("SPELL POWER = " + (string)spellpower_final );
		}
		
		range = 3;
	}
	
	event OnProjectileCollision( pos, normal : Vector, collidingComponent : CComponent, hitCollisionsGroups : array< name >, actorIndex : int, shapeIndex : int )
	{
	
		if(collidingComponent)
			victim = (CGameplayEntity)collidingComponent.GetEntity();
		else
			victim = NULL;

		
		if ( victim && victim.IsAlive() && !victims.Contains(victim) && victim != thePlayer )
		{
			theGame.GetSurfacePostFX().AddSurfacePostFXGroup(pos, 0.3f, 5, 1.f, 5.f, 1);
			
			to_destroy();
		}
		else
		if ( ( hitCollisionsGroups.Contains( 'Terrain' ) || hitCollisionsGroups.Contains( 'Static' ) || hitCollisionsGroups.Contains( 'Water' ) || hitCollisionsGroups.Contains( 'Foliage' ) ) && active )
		{
			theGame.GetSurfacePostFX().AddSurfacePostFXGroup(pos, 0.3f, 5, 1.f, 5.f, 1);
			
			to_destroy();
		}
	}
	
	function to_destroy()
	{
		active = false;
		RemoveTimer('check_targets');
		RemoveTimer('play_eff');
		check_targets_fire();
		StopProjectile();
		DestroyAllEffects();
		PlayEffect( 'explosion' );
		DestroyAfter(5);
		SoundEvent("fx_fire_burning_body_strong_loop_end");
		SoundEvent("fx_fire_burning_strong_end");
		SoundEvent("monster_dracolizard_combat_fireball_hit");

	}
	
	event OnDestroyed()
	{
	}
	
	function check_targets_fire()
	{
		entities.Clear();
		FindGameplayEntitiesInSphere( entities, this.GetWorldPosition(), range, 10 );
		
		if ( entities.Size() > 0 )
		for( i = 0; i < entities.Size(); i += 1 )
		{
			if ( !collidedEntities2.Contains(entities[i]) && entities[i] != thePlayer && entities[i] != this && !entities[i].HasTag('spells_custom_projs') )
			{
				entities[i].OnIgniHit( NULL );
				collidedEntities2.PushBack(entities[i]);
				DealDamageToVictimProj( entities[i] );
			}
		}
	}
	
	function DealDamageToVictimProj( victim : CGameplayEntity )
	{
		var action 								: W3DamageAction;
		var victimtarget						: CActor;
		
		victimtarget = (CActor)victim;
		if ( victimtarget && victimtarget != thePlayer && spells_checkAttitude( victimtarget ) && victimtarget.IsAlive() ) 
		{
			damage = get_damage_value_for_projectile( victimtarget, spellpower_final );
			if ( !HasTag('spells_from_sign') )
			{
				damage += damage * get_manual_aiming_dmg_mod();	  
			}
			//theGame.witcherLog.AddMessage("DAMAGE ORIGINAL " + damage );
			if ( VecDistance2D( this.GetWorldPosition(), victim.GetWorldPosition() ) > 0.5 )
			{
				damage -= damage * VecDistance2D( this.GetWorldPosition(), victim.GetWorldPosition() ) * 0.1;
			}
			//theGame.witcherLog.AddMessage("DAMAGE ACTUAL " + damage );
			
			action = new W3DamageAction in theGame.damageMgr;
			action.Initialize(thePlayer,victimtarget,this,thePlayer.GetName(),EHRT_Heavy,CPS_Undefined,false, false, true, false );
			action.SetProcessBuffsIfNoDamage(true);
			action.SetCanPlayHitParticle( true );
			
			if ( RandF() <=0.2 )
			{
				action.AddEffectInfo( EET_Burning, 2 );
				//theGame.witcherLog.AddMessage("DURATION " + MaxF( 3, MinF( 8, spellpower_final*3 ) ) );
			}
			
		
			action.AddDamage( theGame.params.DAMAGE_NAME_FIRE, sp_fire_dmg_mod() * damage  );
			//theGame.witcherLog.AddMessage("DURATION " + MaxF( 3, MinF( 8, spellpower_final*3 ) ) );
			
			if ( spells_can_dismember( victimtarget ) )
			{
				action.SetForceExplosionDismemberment();
			}
			
			theGame.damageMgr.ProcessAction( action );
			delete action;
			
			effect_entity = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.fire_gnosis_effects, true, victimtarget );
			effect_entity.PlayEffect( 'flame' );
			effect_entity.DestroyAfter(5);
			
			victims.PushBack(victim);
		}
	}
}



class W3FireentityLine extends W3TraceGroundProjectile
{
	var action 				: W3DamageAction;
	var damage 				: float;
	var spellpower_final 	: float;
	var lastpos, pos		: Vector;

	event OnSpawned( spawnData : SEntitySpawnData )
	{	
		spellpower_final = GetMagicVigil().get_magic_spellpower();
	}
	
	event OnProjectileCollision( pos, normal : Vector, collidingComponent : CComponent, hitCollisionsGroups : array< name >, actorIndex : int, shapeIndex : int )
	{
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
			victim.OnIgniHit( NULL );
		
			damage = get_damage_value_for_cone_far( (CActor)victim, spellpower_final );
		
			action = new W3DamageAction in this;
			action.Initialize(thePlayer,victim,this,thePlayer.GetName(),EHRT_None,CPS_Undefined,false,false,true,false);
			action.SetProcessBuffsIfNoDamage(true);
			action.AddDamage(theGame.params.DAMAGE_NAME_FIRE, sp_fire_dmg_mod() * damage );
			action.SetHitEffect('igni_cone_hit', false, false);
			action.SetHitEffect('igni_cone_hit', true, false);
			action.SetHitReactionType(EHRT_Igni, false);
			action.SetHitAnimationPlayType(EAHA_Default);
			
			if ( RandF() <=0.15 )
			{
				action.AddEffectInfo( EET_Burning, 2 );
				//theGame.witcherLog.AddMessage("DURATION " + MaxF( 3, MinF( 8, spellpower_final*3 ) ) );
			}
			
			if ( spells_can_dismember( (CActor)victim ) )
			{
				action.SetForceExplosionDismemberment();
			}
			
			theGame.damageMgr.ProcessAction( action );
			collidedEntities.PushBack(victim);
			delete action;
		}
	}
}


class W3IceentityBolt extends W3AdvancedProjectile
{
	var boneName 					: name;
	var actorVictim					: CActor;
	var dmg_action                  : W3DamageAction;
	var victimsand					: CNewNPC;	
	var entities 					: array< CGameplayEntity >;
	var i	 						: int;
	var lastCollisionFxPos 			: Vector;
	var spellpower 					: SAbilityAttributeValue;
	var damage						: Float;
	var ent 						: CEntity;
	var victims						: array<CGameplayEntity>;
	var spellpower_final			: float;
	var comp						: CMeshComponent;
	var rot 						: EulerAngles;
	var rotg 						: EulerAngles;
	var x,y,z			            : float;
	var rand 						: float;
	var shootPos					: Vector;
	var actorShoot					: CActor;
	var targetPosition				: Vector;
	var angleDist					: float;
	var dist						: float;
	var preH						: float;


	event OnSpawned( spawnData : SEntitySpawnData )
	{
		//rand = RandRangeF( 1.5, 0.5 );
	}
	
	function shootProj( pos : Vector, ac : CActor, time :float )
	{
		shootPos = pos;
		actorShoot = ac;
		AddTimer('delayedShoot', time );
	}
	timer function delayedShoot( dt : float , id : int)
	{
		GetMagicVigil().findActorTarget();
	
		actorShoot = GetMagicVigil().actor;
	
		if ( !actorShoot )
		{
			ShootProjectileAtPosition(0, 30, shootPos + randomLeftRightVector_Spells( this, -2, 2 ) );
		}
		else
		{
			/*
			targetPosition = actorShoot.GetBoneWorldPosition( spells_get_pelvis_name( actorShoot ) );
			angleDist = NodeToNodeAngleDistance( actorShoot, thePlayer );
			dist = VecDistance2D( targetPosition, thePlayer.GetWorldPosition() );
			preH = thePlayer.GetHeading() - angleDist;
		
			shootPos = GetWorldPosition() + VecFromHeading( AngleNormalize180( preH + RandRangeF( 0.1, -0.1 )* dist ) ) * dist;
			shootPos.Z = targetPosition.Z;
			*/
			
			/*
			targetPosition = actorShoot.GetBoneWorldPosition( spells_get_pelvis_name( actorShoot ) );
			targetPosition += VecConeRand( actorShoot.GetHeading(), 180, 0.1, 0.2 );
			//targetPosition += VecRingRand( 0.5, 2 );
			*/
			
			/*
			targetPosition = actorShoot.GetBoneWorldPosition( spells_get_pelvis_name( actorShoot ) );
			targetPosition += VecConeRand( actorShoot.GetHeading(), 180, 0.1, 1.5 );
			targetPosition.Z += RandRangeF( 0.7, -0.2 );
			shootPos = targetPosition;
			*/
			
			//targetPosition 		= actorShoot.GetWorldPosition();
			targetPosition 		= actorShoot.PredictWorldPosition( VecDistance2D( actorShoot.GetWorldPosition(), GetWorldPosition() ) / 30 );
			targetPosition.Z 	+= ((CMovingPhysicalAgentComponent)actorShoot.GetMovingAgentComponent()).GetCapsuleHeight() * RandRangeF( 1, 0.2 );
			shootPos 			= GetWorldPosition() + ( targetPosition - GetWorldPosition() );
			shootPos			+= randomLeftRightVector_Spells( this, -1, 1 );
			
			ShootProjectileAtPosition(0, 30, shootPos );
		}
	}
	
	event OnProjectileInit()
	{
		comp = (CMeshComponent)this.GetComponentByClassName('CMeshComponent');
	
		if ( HasTag('spells_from_sign') )
		{
			x = 0.25;
			y = 0.25;
			z = 1.5;
		
			spellpower_final = GetMagicVigil().get_magic_spellpower();
			comp.SetScale( Vector( 0, 0, 0 ) );
		}
		else
		{
			x = 0.8;
			y = 0.8;
			z = 3;
			
			spellpower_final = get_spellpower_spells( true );
			comp.SetScale( Vector( x, y, z ) );
		}
		
		GetMagicVigil().set_magic_spellpower( spellpower_final );
		
		rot = comp.GetLocalRotation();
		rot.Pitch -= 90;
		comp.SetRotation( rot );
		PlayEffect('frozen');
		PlayEffect('trail');
		PlayEffect('trail3');
	}
	event OnProjectileShot( targetCurrentPosition : Vector, optional target : CNode )
	{
		if ( HasTag('spells_from_sign') )
		{
			comp.SetScale( Vector( x, y, z ) );
		}
	
		PlayEffect('trail2');
		SoundEvent("monster_golem_dao_cmb_swoosh_light");
	}
	
	
	timer function destroy_proj( dt : float , id : int)
	{
		AddTimer('thaw', 0.01, true );
	}
	timer function thaw( dt : float , id : int)
	{
		x -= 0.05;
		y -= 0.05;
		z -= 0.15;
		if ( x <= 0 || y <= 0 || z <= 0 )
		{ 
			comp.SetScale( Vector( 0, 0, 0 ) );
			Destroy(); 
		}
		comp.SetScale( Vector( x, y, z ) );
	}
	
	event OnDestroyed()
	{
	}
	
	event OnProjectileCollision( pos, normal : Vector, collidingComponent : CComponent, hitCollisionsGroups : array< name >, actorIndex : int, shapeIndex : int )
	{
		var meshComponent		: CMeshComponent;
		var arrowHitPos			: Vector;
		var arrowSize			: Vector;
		var boundingBox			: Box;
		var res 				: bool;
		var headshot			: bool;
	
		if ( hitCollisionsGroups.Contains( 'Terrain' ) || hitCollisionsGroups.Contains( 'Static' ) || hitCollisionsGroups.Contains( 'Foliage' ) )
		{
			StopEffect('trail');
			StopEffect('trail2');
			StopEffect('trail3');
			StopProjectile();
			AddTimer('destroy_proj', 5);
			
			this.SoundEvent("cmb_arrow_impact_dirt");
			
			arrowHitPos = pos;
			boundingBox = comp.GetBoundingBox();
			arrowSize = boundingBox.Max - boundingBox.Min;
			arrowHitPos += RotForward(  this.GetWorldRotation() ) * arrowSize.X * -0.3; 
			//arrowHitPos += RotForward(  this.GetWorldRotation() ) * arrowSize.X * 0.1f; 
			
			Teleport( arrowHitPos );
			
			FactsAdd("Stealth_shouldReactToArdatArrow",, 1 );
		}
		
		if(collidingComponent)
			victim = (CGameplayEntity)collidingComponent.GetEntity();
		
		if( collidingComponent )
		{	
			actorVictim = (CActor)victim;
			
			if ( victim && !collidedEntities.Contains(victim) && victim != thePlayer && spells_checkAttitude( actorVictim ) && victim.IsAlive())
			{
				StopEffect('trail');
				StopEffect('trail2');
				StopEffect('trail3');
				StopProjectile();
				AddTimer('destroy_proj', 5);
				
				collidedEntities.PushBack(victim);
			
				victim.SoundEvent( 'ep2_mutations_09_bolt_impact_armor_type' );
				
				if ( hitCollisionsGroups.Contains( 'Ragdoll' ) && actorVictim )
				{
					boneName = ((CMovingPhysicalAgentComponent)actorVictim.GetMovingAgentComponent()).GetRagdollBoneName(actorIndex);
					
					if ( ((CNewNPC)victim) )
					{
						if ( boneName == 'head' || boneName == 'neck' || boneName == 'hroll' || ( boneName == 'pelvis' && ((CNewNPC)victim).IsHuman() ) )
						{
							headshot = true;	
						}
					}
					
					if ( !HasTag('spells_from_sign') )
					{
						if ( check_for_disarming2_spells( actorIndex, actorVictim) )
						{
							actorVictim.DropItemFromSlot( 'r_weapon', true );
						}
					}
					
					if( IsNameValid(boneName) )
					{
					
						arrowHitPos = pos;
						boundingBox = comp.GetBoundingBox();
						arrowSize = boundingBox.Max - boundingBox.Min;
						arrowHitPos += RotForward(  this.GetWorldRotation() ) * arrowSize.X * -0.3; 
						//arrowHitPos += RotForward(  this.GetWorldRotation() ) * arrowSize.X * 0.1f; 
					
						if ( boneName )
						{
							res = this.CreateAttachmentAtBoneWS(actorVictim, boneName, arrowHitPos, this.GetWorldRotation());
						}
						else
						{
							res = this.CreateAttachmentAtBoneWS(actorVictim, 'torso3', arrowHitPos, this.GetWorldRotation());
						}
					
						if ( !res )
						{
							comp.SetScale( Vector( 0, 0, 0 ) );
							DestroyAfter( 1 );
							DestroyEffect('trail3');
						}
					}
					else
					{
						comp.SetScale( Vector( 0, 0, 0 ) );
						DestroyAfter( 1 );
						DestroyEffect('trail3');
					}
				}
				else
				{
					comp.SetScale( Vector( 0, 0, 0 ) );
					DestroyAfter( 1 );
					DestroyEffect('trail3');
				}
				
				DealDamageToVictimProj( victim, headshot );
			}
		}
	}
	
	function DealDamageToVictimProj( victim : CGameplayEntity, headshot : bool )
	{
		var action 								: W3DamageAction;
		var victimtarget						: CActor;
		
		victimtarget = (CActor)victim;
		if ( victimtarget && victimtarget != thePlayer && spells_checkAttitude( victimtarget ) && victimtarget.IsAlive() ) 
		{
			damage = get_damage_value_for_projectile( victimtarget, spellpower_final );
			if ( !HasTag('spells_from_sign') )
			{
				damage += damage * get_manual_aiming_dmg_mod();	  
			}
			else
			{
				damage *= 0.15;
			}
			
			victimtarget.AddTag('iceEntitySlow');
			
			action = new W3DamageAction in theGame.damageMgr;
			action.Initialize(thePlayer,victimtarget,this,thePlayer.GetName(),EHRT_None,CPS_Undefined,false, false, true, false );
			action.SetProcessBuffsIfNoDamage(true);
			action.SetCanPlayHitParticle( true );
			action.SetHitAnimationPlayType(EAHA_ForceNo);
			
			if ( headshot )
			{
				action.SetHeadShot();
			}
			
			action.AddDamage(theGame.params.DAMAGE_NAME_ELEMENTAL, sp_elem_dmg_mod() * damage * 0.5 );
			action.AddDamage(theGame.params.DAMAGE_NAME_FROST, sp_frost_dmg_mod() * damage * 0.5 );
		
			if ( !victimtarget.HasBuff( EET_LongStagger ) )
			{
				action.AddEffectInfo( EET_LongStagger );
			}
			
			action.AddEffectInfo( EET_SpellsSlowDownAverage, MaxF( 5, MinF( 13, spellpower_final * 3 ) ) );
			
			//action.AddEffectInfo( EET_Stagger );
			//theGame.witcherLog.AddMessage("DURATION " + MaxF( 3, MinF( 8, spellpower_final*3 ) ) );
			
			if ( spells_can_dismember( victimtarget ) )
			{
				action.SetForceExplosionDismemberment();
			}
			
			theGame.damageMgr.ProcessAction( action );
			delete action;
			
			victimtarget.RemoveTag('iceEntitySlow');
			
			collidedEntities.PushBack(victim);
		}
	}
}


class W3IceentityLine extends W3TraceGroundProjectile
{
	var action 				: W3DamageAction;
	var damage 				: float;
	var spellpower_final 	: float;

	event OnSpawned( spawnData : SEntitySpawnData )
	{	
		spellpower_final = GetMagicVigil().get_magic_spellpower();
		//theGame.witcherLog.AddMessage("W3IceentityLine "  );
	}
	
	event OnProjectileCollision( pos, normal : Vector, collidingComponent : CComponent, hitCollisionsGroups : array< name >, actorIndex : int, shapeIndex : int )
	{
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
			damage = get_damage_value_for_cone_far( (CActor)victim, spellpower_final );
		
			action = new W3DamageAction in this;
			action.Initialize(thePlayer,victim,this,thePlayer.GetName(),EHRT_None,CPS_Undefined,false,false,true,false);
			action.SetProcessBuffsIfNoDamage(true);
			action.AddEffectInfo(EET_Knockdown, 2 );
			action.AddDamage(theGame.params.DAMAGE_NAME_ELEMENTAL, sp_elem_dmg_mod() * damage * 0.5 );
			action.AddDamage(theGame.params.DAMAGE_NAME_FROST, sp_frost_dmg_mod() * damage * 0.5 );
			
			if ( spells_can_dismember( (CActor)victim ) )
			{
				action.SetForceExplosionDismemberment();
			}
			
			theGame.damageMgr.ProcessAction( action );
			collidedEntities.PushBack(victim);
			delete action;
		}
	}
}


class W3SpellsStoneProj extends CProjectileTrajectory 
{	
	var damage 						: Float; 
	var effect						: CEntity;
	var spellpower 					: SAbilityAttributeValue;
	var ghpois						: SCustomEffectParams;
	var victims						: array<CGameplayEntity>;
	var spellpower_final			: float;
	var comp						: CMeshComponent;
	var rot 						: EulerAngles;
	var actorVictim					: CActor;
	var destPos						: Vector;
	var acc							: float;
	var x, y, z						: float;
	var signCast					: int;
	var rot0						: int;
	var headshot					: bool;
	
	event OnSpawned( spawnData : SEntitySpawnData )
	{
		comp = (CMeshComponent)this.GetComponentByClassName('CMeshComponent');
	}
	
	function rise()
	{
		var plPos : Vector;
	
		if ( RandF() <0.5 )
		{
			rot0 = 1;
		}
		else
		{
			rot0 = -1;
		}
	
		signCast = 1;
	
		x = 0;
		y = 0;
		z = 0;
	
		comp.SetScale( Vector ( x, y, z ) );
		
		AddTimer( 'riseTimer', 0.0001f, true );
		AddTimer( 'rotate_stone0', 0.0001f, true );
		AddTimer( 'incSize', 0.01f, true );
		
		plPos		= thePlayer.GetWorldPosition();
		destPos 	= GetWorldPosition();
		destPos.Z 	= plPos.Z;
		destPos 	+= Vector( 0, 0, RandRangeF( 2, 0.7 ) );
		
		acc = VecDistance( GetWorldPosition(), destPos ) / 1;
	}
	
	timer function incSize( dt : float , id : int)
	{
		x += 0.005;
		y += 0.005;
		z += 0.005;
		if ( x >= 0.069 )
		{ 
			RemoveTimer('incSize');
		}
		comp.SetScale( Vector( x, y, z ) );
	}
	
	timer function riseTimer( dt : float , id : int)
	{
		var projPos 		: Vector;
		var distTo			: float;
		var affPos			: Vector;
	
		projPos = GetWorldPosition();
		distTo = VecDistanceSquared( projPos, destPos );
		affPos = projPos + VecNormalize( destPos - projPos  ) * acc * dt;

		if ( VecDistanceSquared( projPos, affPos ) < distTo )
		{
			Teleport( affPos );
		}
		else
		{
			RemoveTimer('riseTimer');
		}
	}
	
	timer function rotate_stone0( dt : float , id : int)
	{
		rot = comp.GetLocalRotation();
		rot.Yaw += 5*rot0;
		rot.Roll += 5*rot0;
		comp.SetRotation( rot );
	}
	
	function shoot()
	{
		var targetPos, targetPos0, castDir, offSet		: Vector;
		var localPos	: Matrix;
	
		//castDir		= thePlayer.GetHeadingVector();
		
		GetMagicVigil().findActorTarget();
		
		if ( GetMagicVigil().actor )
		{
			//targetPos = GetMagicVigil().actor.GetWorldPosition();
			
			targetPos0 		= GetMagicVigil().actor.PredictWorldPosition( VecDistanceSquared( GetMagicVigil().actor.GetWorldPosition(), GetWorldPosition() ) / (25*25) );
			targetPos0.Z 	+= ((CMovingPhysicalAgentComponent)GetMagicVigil().actor.GetMovingAgentComponent()).GetCapsuleHeight() * RandRangeF( 1, 0.3 );
			
			targetPos 		= GetWorldPosition() + ( targetPos0 - GetWorldPosition() );
			targetPos		+= randomLeftRightVector_Spells( thePlayer, -1.5, 1.5 );
			
			/*
			localPos 		= GetMagicVigil().actor.GetLocalToWorld();
			offSet 			= Vector( 2, 0, 0 );
			targetPos		= VecTransform( localPos, offSet );
			targetPos.Z 	+= ((CMovingPhysicalAgentComponent)GetMagicVigil().actor.GetMovingAgentComponent()).GetCapsuleHeight() * 0.7;
			*/
		}
		else
		{
			castDir			= theCamera.GetCameraDirection();
		
			targetPos 		= thePlayer.GetWorldPosition() + thePlayer.GetWorldForward();
			targetPos.Z 	+= 1.5;
			targetPos 		+= randomLeftRightVector_Spells( thePlayer, -1.5, 1.5 );
			targetPos.Z 	+= RandRangeF( 1, -0.5 );
		}
		
		Init(thePlayer);
		ShootProjectileAtPosition(0, 25, targetPos + castDir*20 );
		
	
		AddTimer( 'rotate_stone1', 0.0001f, true );
	
		signCast = 2;
	}
	
	function shootCancel( wasHit : bool )
	{
		if ( signCast == 1 )
		{
			RemoveTimer('riseTimer');
			RemoveTimer('incSize');
			
			if ( !wasHit )
			{
				ShootProjectileAtPosition( 0, 5, TraceFloor( GetWorldPosition() ) );
			}
			else
			{
				ShootProjectileAtPosition( 0, 25, GetWorldPosition() + VecRingRand( 3, 4 )*10 );
			}
		}
	}
	
	event OnProjectileInit()
	{
		if ( HasTag('spells_from_sign') )
		{
			spellpower_final = GetMagicVigil().get_magic_spellpower();
			//theGame.witcherLog.AddMessage("SPELL POWER = " + (string)spellpower_final + "HAS TAG" + (string)HasTag('spells_from_sign') );
		}
		else
		{
			spellpower_final = get_spellpower_spells( true );
			//theGame.witcherLog.AddMessage("SPELL POWER = " + (string)spellpower_final );
			comp.SetScale( Vector ( 0.2, 0.2, 0.2 ) );
			SoundEvent("monster_golem_dao_cmb_swoosh_heavy");
		}
		
		GetMagicVigil().set_magic_spellpower( spellpower_final );
		
		RemoveTimer('rotate_stone0');
		AddTimer( 'rotate_stone1', 0.0001f, true );
	}
	
	timer function rotate_stone1( dt : float , id : int)
	{
		rot = comp.GetLocalRotation();
		rot.Yaw += 40;
		rot.Roll += 40;
		comp.SetRotation( rot );
	}
	
	event OnProjectileCollision( pos, normal : Vector, collidingComponent : CComponent, hitCollisionsGroups : array< name >, actorIndex : int, shapeIndex : int )
	{
		if ( IsStopped() )
		{
			return true;
		}
		
		if(collidingComponent)
			victim = (CGameplayEntity)collidingComponent.GetEntity();
		else
			victim = NULL;
			
		actorVictim = (CActor)victim;
		
		if ( victim && victim.IsAlive() && !victims.Contains(victim) && victim != thePlayer )
		{
			if ( !HasTag('spells_from_sign') )
			{
				if ( hitCollisionsGroups.Contains( 'Ragdoll' ) && actorVictim )
				{
					if ( check_for_disarming2_spells( actorIndex, actorVictim) )
					{
						actorVictim.DropItemFromSlot( 'r_weapon', true );
					}
				}
			}
		
			DealDamageToVictimProj( victim );
		}
		else if ( hitCollisionsGroups.Contains( 'Terrain' ) || hitCollisionsGroups.Contains( 'Static' ) || hitCollisionsGroups.Contains( 'Water' ) || hitCollisionsGroups.Contains( 'Foliage' ) )
		{
			stop_stone();
		}
		
		FactsAdd("Stealth_shouldReactToArdatArrow",, 1 );
	}
	
	function stop_stone()
	{
		RemoveTimer('rotate_stone1');
		StopProjectile();
		DestroyAllEffects();
		ApplyAppearance( 'empty' );
		PlayEffect('impact');
		SoundEvent("monster_golem_dao_dialog_mv_fs_dirt");
		comp.SetScale( Vector ( 0.f, 0.f, 0.f ) );
		
		//DestroyAfter(5);
	}
	
	function DealDamageToVictimProj( victim : CGameplayEntity )
	{
		var action 								: W3DamageAction;
		var victimtarget						: CActor;
		
		stop_stone();
		
		victimtarget = (CActor)victim;
		if ( victimtarget && victimtarget != thePlayer && spells_checkAttitude( victimtarget ) && victimtarget.IsAlive() ) 
		{
			damage = get_damage_value_for_projectile( victimtarget, spellpower_final );
			if ( !HasTag('spells_from_sign') )
			{
				damage += damage * get_manual_aiming_dmg_mod();	  
			}
			else
			{
				damage *= 0.15;
			}
			
			
			//theGame.witcherLog.AddMessage("damage " + damage );
			//theGame.witcherLog.AddMessage("spellpower_final " + spellpower_final );
			
			action = new W3DamageAction in theGame.damageMgr;
			action.Initialize(thePlayer,victimtarget,this,thePlayer.GetName(),EHRT_None,CPS_Undefined,false, false, true, false );
			action.SetProcessBuffsIfNoDamage(true);
			//action.SetCanPlayHitParticle( true );
			action.SetHitAnimationPlayType(EAHA_ForceNo);
			
			action.SetHitEffect('');
			action.SetHitEffect('', true );
			action.SetHitEffect('', false, true);
			action.SetHitEffect('', true, true);
			
			if ( headshot )
			{
				action.SetHeadShot();
			}
		
			action.AddDamage( theGame.params.DAMAGE_NAME_ELEMENTAL, sp_elem_dmg_mod() * damage  );
			//if ( !victimtarget.HasBuff( EET_LongStagger ) )
			//{
			//	action.AddEffectInfo( EET_LongStagger );
			//}
			//else
			//{
				action.SetHitAnimationPlayType(EAHA_Default);
				action.SetHitReactionType(EHRT_Heavy);
			//}
			//theGame.witcherLog.AddMessage("DURATION " + MaxF( 3, MinF( 8, spellpower_final*3 ) ) );
			
			if ( spells_can_dismember( victimtarget ) )
			{
				action.SetForceExplosionDismemberment();
			}
			
			theGame.damageMgr.ProcessAction( action );
			delete action;
			
			victims.PushBack(victim);
		}
	}
	
	event OnDestroyed()
	{
		//theGame.witcherLog.AddMessage("stone DESTROYED");
	}
}


class W3SpellsRockPillar extends CGameplayEntity 
{	
	var entities_trap															: array< CGameplayEntity >;
	var victim 																	: CActor;
	var damage_action 															: W3DamageAction;
	var i 																		: int;
	var damage_val          													: float;
	var spellpower_final 														: float;
	
	event OnSpawned( spawnData : SEntitySpawnData )
	{
		AddTimer( 'apply_dmg_effect',0.3 );
		spellpower_final = GetMagicVigil().get_magic_spellpower();
	}
	
	timer function apply_dmg_effect(deltaTime : float, id : int) 
	{
		FindGameplayEntitiesInSphere(entities_trap, GetWorldPosition(), 1, 100 );
		if( entities_trap.Size()>0 )
		{
			for ( i = 0; i <= entities_trap.Size(); i+=1 )
			{
				victim = (CActor)entities_trap[i];
				
				if ( victim != thePlayer && spells_checkAttitude( victim ) )
				{
					damage_val = get_damage_value_for_cone_far( victim, spellpower_final );
				
					damage_action =  new W3DamageAction in this;
					damage_action.Initialize(thePlayer,victim,this,thePlayer.GetName()+"_sign",EHRT_None,CPS_Undefined,false, false, true, false );
					damage_action.SetProcessBuffsIfNoDamage(true);
					damage_action.SetHitEffect('');
					damage_action.SetHitEffect('', true );
					damage_action.SetHitEffect('', false, true);
					damage_action.SetHitEffect('', true, true);
					
					damage_action.AddDamage( theGame.params.DAMAGE_NAME_ELEMENTAL, sp_elem_dmg_mod() * damage_val );
					if( RandF()<0.2 ) 
					{ 
						damage_action.AddEffectInfo(EET_Knockdown, 2 );
					}
					else
					{ 
						damage_action.AddEffectInfo(EET_Stagger );
					}
					
					if ( spells_can_dismember( victim ) )
					{
						damage_action.SetForceExplosionDismemberment();
					}
					
					theGame.damageMgr.ProcessAction( damage_action );
					delete damage_action;
				}
			}
		}
	}
}


class W3RockwatcherLine extends W3TraceGroundProjectile
{
	var action 				: W3DamageAction;
	var damage 				: float;
	var spellpower_final 	: float;

	event OnSpawned( spawnData : SEntitySpawnData )
	{	
		spellpower_final = GetMagicVigil().get_magic_spellpower();
	}
	
	event OnProjectileCollision( pos, normal : Vector, collidingComponent : CComponent, hitCollisionsGroups : array< name >, actorIndex : int, shapeIndex : int )
	{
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
			damage = get_damage_value_for_cone_far( (CActor)victim, spellpower_final );
		
			action = new W3DamageAction in this;
			action.Initialize(thePlayer,victim,this,thePlayer.GetName(),EHRT_None,CPS_Undefined,false,false,true,false);
			action.SetProcessBuffsIfNoDamage(true);
			action.AddEffectInfo(EET_Knockdown, 2 );
			action.AddDamage(theGame.params.DAMAGE_NAME_ELEMENTAL, sp_elem_dmg_mod() * damage );	
			
			if ( spells_can_dismember( (CActor)victim ) )
			{
				action.SetForceExplosionDismemberment();
			}
			
			theGame.damageMgr.ProcessAction( action );
			collidedEntities.PushBack(victim);
			delete action;
		}
	}
}

class W3PermafrostDummy extends CProjectileTrajectory
{
	var fxEntity 						: CEntity;
	var comp 							: CEffectDummyComponent;
	var position 						: Vector;
	var position_0						: Vector;
	var position_1						: Vector;
	var outPosition						: Vector;
	var outNormal						: Vector;
	var position_init					: Vector;
	var i								: Int;
	var burn_ground						: CEntity;
	var temp							: string;
	var rotation 						: EulerAngles;
	var effect_name 					: name;
	var entities						: array<CGameplayEntity>;
	var entities_col					: array<CGameplayEntity>;
	var target 							: CActor;
	var targets 						: array<CActor>;
	var damage_action					: W3DamageAction;
	var damage_value					: float;
	var effect_entity					: CEntity;
	
	
	event OnSpawned( spawnData : SEntitySpawnData )
	{
		SoundEvent('ep2_mutations_06_frosty_aard');
		SoundEvent("sign_aard_blast");
	
		for( i = 4; i <= 14; i += 2 )   
		{ theGame.GetSurfacePostFX().AddSurfacePostFXGroup(GetWorldPosition() + GetMagicVigil().Spells_get_hand_aim()*i, 0.1f+i*0.10, 2.f, 2.f, 20, 0 ); }
		
		AddTimer('check_for_targets_permafrost_cone', 0.01, true );
	}
	
	
	timer function check_for_targets_permafrost_cone ( dt : float, optional id : int)
	{
		FindGameplayEntitiesInCone( entities, GetWorldPosition() + GetWorldForward() * 3, VecHeading( GetWorldForward() * -1 ), 180, 4, 100 );
		if ( entities.Size() >0 )
		{
			for( i = 0; i < entities.Size(); i += 1 )
			{
				if ( !entities_col.Contains( entities[i] ) && !entities[i].HasTag('spells_custom_projs') )
				{
					entities_col.PushBack( entities[i] );
					
					entities[i].OnAardHit( NULL );
					
					target = (CActor)entities[i];
					if ( target && target != thePlayer && spells_checkAttitude( target ) && target.IsAlive() )
					{
						damage_value = get_damage_value_for_cone_far( target, GetMagicVigil().get_magic_spellpower() );
						
						damage_action =  new W3DamageAction in this;
						damage_action.Initialize(thePlayer,target,this,thePlayer.GetName()+"_sign",EHRT_Heavy,CPS_Undefined,false, false, true, false );
						damage_action.SetProcessBuffsIfNoDamage(true);
						damage_action.SetCanPlayHitParticle(false);
						damage_action.SetHitAnimationPlayType(EAHA_Default);
						
						if ( RandF() <=0.25 )
						{
							damage_action.AddEffectInfo( EET_SlowdownFrost, 3 );
							//theGame.witcherLog.AddMessage("DURATION " + MaxF( 3, MinF( 8, spellpower_final*3 ) ) );
						}
						damage_action.AddDamage( theGame.params.DAMAGE_NAME_FROST, sp_frost_dmg_mod() * damage_value );
						
						effect_entity = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.permafrost_effects, true, target );
						effect_entity.PlayEffect( 'flame_from_cone' );
						effect_entity.DestroyAfter(5);
						
						if ( spells_can_dismember( target ) )
						{
							damage_action.SetForceExplosionDismemberment();
						}
						
						theGame.damageMgr.ProcessAction( damage_action );
						delete damage_action;
					}
				}
			}
		}
	}
	
	event OnRangeReached()
	{
		StopProjectile();
		RemoveTimer('check_for_targets_permafrost_cone');
	}
}


class W3PermafrostSpear extends CProjectileTrajectory
{
	var damage 						: Float; 
	var effect						: CEntity;
	var spellpower 					: SAbilityAttributeValue;
	var ghpois						: SCustomEffectParams;
	var victims						: array<CGameplayEntity>;
	var spellpower_final			: float;
	var comp						: CMeshComponent;
	var range						: float;
	
	event OnSpawned( spawnData : SEntitySpawnData )
	{
		SoundEvent("magic_sorceress_vfx_fireball_fire_fx_loop_start");
		comp = (CMeshComponent)this.GetComponentByClassName('CMeshComponent');
		comp.SetScale( Vector ( 0.f, 0.f, 0.f ) );
		
		range = 3;
	}
	
	event OnProjectileInit()
	{
		if ( HasTag('spells_from_sign') )
		{
			spellpower_final = GetMagicVigil().get_magic_spellpower();
			//theGame.witcherLog.AddMessage("SPELL POWER = " + (string)spellpower_final + "HAS TAG" + (string)HasTag('spells_from_sign') );
		}
		else
		{
			spellpower_final = get_spellpower_spells( true );
			//theGame.witcherLog.AddMessage("SPELL POWER = " + (string)spellpower_final );
		}
	}
	
	event OnProjectileCollision( pos, normal : Vector, collidingComponent : CComponent, hitCollisionsGroups : array< name >, actorIndex : int, shapeIndex : int )
	{
		if ( IsStopped() )
		{
			return true;
		}
		
		if(collidingComponent)
			victim = (CGameplayEntity)collidingComponent.GetEntity();
		else
			victim = NULL;

		
		if ( victim && victim.IsAlive() && !victims.Contains(victim) && victim != thePlayer )
		{
			DealDamageProj();
		}
		else if ( hitCollisionsGroups.Contains( 'Terrain' ) || hitCollisionsGroups.Contains( 'Static' ) || hitCollisionsGroups.Contains( 'Water' ) || hitCollisionsGroups.Contains( 'Foliage' ) )
		{
			DealDamageProj();
		}
		
		FactsAdd("Stealth_shouldReactToSpellsProjectile",, 1 );
	}
	
	function DealDamageProj()
	{
		var ent 				: CEntity;
		var damageAreaEntity 	: CDamageAreaEntity;
		var entities	 		: array<CGameplayEntity>;
		var i					: int;
		var surface				: CGameplayFXSurfacePost;
		
		FindGameplayEntitiesInSphere( entities, GetWorldPosition(), range, 100 );
		for( i = 0; i < entities.Size(); i += 1 )
		{
			DealDamageToVictimProj( entities[i] );
		}
		SoundEvent("magic_sorceress_vfx_fireball_fire_fx_loop_stop");
		StopProjectile();
		StopAllEffects();
		PlayEffect('explode');
	}
	
	function DealDamageToVictimProj( victim : CGameplayEntity )
	{
		var action 								: W3DamageAction;
		var victimtarget						: CActor;
		
		if ( !victim.HasTag('spells_custom_projs') )
		{
			victim.OnAardHit( NULL );
		}
		victimtarget = (CActor)victim;
		
		if ( victimtarget && victimtarget != thePlayer && spells_checkAttitude( victimtarget ) && victimtarget.IsAlive() ) 
		{
			damage = get_damage_value_for_projectile( victimtarget, spellpower_final );
			if ( !HasTag('spells_from_sign') )
			{
				damage += damage * get_manual_aiming_dmg_mod();	  
			}
			
			if ( VecDistance2D( this.GetWorldPosition(), victim.GetWorldPosition() ) > 0.5 )
			{
				damage -= damage * VecDistance2D( this.GetWorldPosition(), victim.GetWorldPosition() ) * 0.1;
			}
			
			action = new W3DamageAction in theGame.damageMgr;
			action.Initialize(thePlayer,victimtarget,this,thePlayer.GetName(),EHRT_Heavy,CPS_Undefined,false, false, true, false );
			action.SetProcessBuffsIfNoDamage(true);
			action.SetCanPlayHitParticle(false);
			
			action.AddDamage( theGame.params.DAMAGE_NAME_FROST, sp_frost_dmg_mod() * damage );
			if ( RandF() <=0.25 )
			{
				action.AddEffectInfo( EET_SlowdownFrost, 3 );
				//theGame.witcherLog.AddMessage("DURATION " + MaxF( 3, MinF( 8, spellpower_final*3 ) ) );
			}
			
			if ( spells_can_dismember( victimtarget ) )
			{
				action.SetForceExplosionDismemberment();
			}
			
			theGame.damageMgr.ProcessAction( action );
			delete action;
			
			effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.permafrost_effects, true, victimtarget );
			effect.PlayEffect( 'flame_from_cone' );
			effect.DestroyAfter(5);
			
		}
		victims.PushBack(victim);
	}
}

class W3FireGnosisDummy extends CProjectileTrajectory
{
	var fxEntity 						: CEntity;
	var comp 							: CEffectDummyComponent;
	var position 						: Vector;
	var position_0						: Vector;
	var position_1						: Vector;
	var outPosition						: Vector;
	var outNormal						: Vector;
	var position_init					: Vector;
	var i								: Int;
	var burn_ground						: CEntity;
	var temp							: string;
	var rotation 						: EulerAngles;
	var effect_name 					: name;
	var entities						: array<CGameplayEntity>;
	var entities_col					: array<CGameplayEntity>;
	var target 							: CActor;
	var targets 						: array<CActor>;
	var damage_action					: W3DamageAction;
	var damage_value					: float;
	var effect_entity					: CEntity;
	
	
	event OnSpawned( spawnData : SEntitySpawnData )
	{
		//PlayEffect( 'fire' );
		
		rotation = thePlayer.GetWorldRotation();
		rotation.Yaw += 90;
		
		position_0 = GetMagicVigil().Spells_get_hand_pos();
		position_1 = GetMagicVigil().Spells_get_hand_aim();

		AddTimer('effect_sparks', 0.3 );
		
		for( i = 6; i <= 10; i += 2 )   
		{ theGame.GetSurfacePostFX().AddSurfacePostFXGroup( GetWorldPosition() + GetMagicVigil().Spells_get_hand_aim() * i, 0.3f + i*0.05, 5.f, 2.f, 10, 1 ); }
		
		AddTimer('check_for_targets_fire_cone', 0.01, true );
	}
	
	
	timer function effect_sparks ( dt : float, optional id : int)
	{
		var z : float;
		
		temp = "dlc\magicspellsrev\data\entities\fire_gnosis.w2ent";
		effect_name = 'fire_gnosis_burn_ground';
	
		for(z = 1; z <= 10; z += 2.9 )   
		{
			burn_ground = theGame.CreateEntity( getQSSpawner().FireGnosisSpells.fire_gnosis, position_0 + position_1 * z, rotation );
			burn_ground.PlayEffect( effect_name );
			burn_ground.DestroyAfter(5);	
		}
	}
	
	timer function check_for_targets_fire_cone ( dt : float, optional id : int)
	{
		FindGameplayEntitiesInCone( entities, GetWorldPosition() + GetWorldForward() * 3, VecHeading( GetWorldForward() * -1 ), 180, 4, 100 );
		if ( entities.Size() >0 )
		{
			for( i = 0; i < entities.Size(); i += 1 )
			{
				if ( !entities_col.Contains( entities[i] ) && !entities[i].HasTag('spells_custom_projs') )
				{
					entities_col.PushBack( entities[i] );
					
					entities[i].OnIgniHit( NULL );
					
					target = (CActor)entities[i];
					if ( target && target != thePlayer && spells_checkAttitude( target ) && target.IsAlive() )
					{
						damage_value = get_damage_value_for_cone_far( target, GetMagicVigil().get_magic_spellpower() );
					
						damage_action =  new W3DamageAction in this;
						damage_action.Initialize(thePlayer,target,this,thePlayer.GetName()+"_sign",EHRT_None,CPS_Undefined,false, false, true, false );
						damage_action.SetProcessBuffsIfNoDamage(true);
						damage_action.SetHitEffect('igni_cone_hit', false, false);
						damage_action.SetHitEffect('igni_cone_hit', true, false);
						damage_action.SetHitReactionType(EHRT_Igni, false);
						damage_action.SetHitAnimationPlayType(EAHA_Default);
						
						if ( RandF() <=0.25 )
						{
							damage_action.AddEffectInfo( EET_Burning, 2 );
							//theGame.witcherLog.AddMessage("DURATION " + MaxF( 3, MinF( 8, spellpower_final*3 ) ) );
						}
						
						damage_action.AddDamage( theGame.params.DAMAGE_NAME_FIRE, sp_fire_dmg_mod() * damage_value );
						
						effect_entity = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.fire_gnosis_effects, true, target );
						effect_entity.PlayEffect( 'flame' );
						effect_entity.DestroyAfter(5);
						
						if ( spells_can_dismember( target ) )
						{
							damage_action.SetForceExplosionDismemberment();
						}
						
						theGame.damageMgr.ProcessAction( damage_action );
						delete damage_action;
					}
				}
			}
		}
	}
	
	event OnRangeReached()
	{
		StopProjectile();
		StopEffect('fire');
		RemoveTimer('check_for_targets_fire_cone');
	}
}

class W3FireGnosisFireball extends CProjectileTrajectory
{
	var damage 						: Float; 
	var gheff						: CEntity;
	var spellpower 					: SAbilityAttributeValue;
	var ghpois						: SCustomEffectParams;
	var victims						: array<CGameplayEntity>;
	var spellpower_final			: float;
	var comp						: CMeshComponent;
	var range						: float;
	
	event OnSpawned( spawnData : SEntitySpawnData )
	{
		comp = (CMeshComponent)this.GetComponentByClassName('CMeshComponent');
		comp.SetScale( Vector ( 0.f, 0.f, 0.f ) );
	}
	
	event OnProjectileInit()
	{
		if ( HasTag('spells_from_sign') )
		{
			spellpower_final = GetMagicVigil().get_magic_spellpower();
			//theGame.witcherLog.AddMessage("SPELL POWER = " + (string)spellpower_final + "HAS TAG" + (string)HasTag('spells_from_sign') );
		}
		else
		{
			spellpower_final = get_spellpower_spells( true );
			//theGame.witcherLog.AddMessage("SPELL POWER = " + (string)spellpower_final );
		}
		
		range = 1.5;
	}
	
	event OnProjectileCollision( pos, normal : Vector, collidingComponent : CComponent, hitCollisionsGroups : array< name >, actorIndex : int, shapeIndex : int )
	{
		if ( IsStopped() )
		{
			return true;
		}
		
		if(collidingComponent)
			victim = (CGameplayEntity)collidingComponent.GetEntity();
		else
			victim = NULL;

		
		if ( victim && victim.IsAlive() && !victims.Contains(victim) && victim != thePlayer )
		{
			DealDamageProj();
		}
		else if ( hitCollisionsGroups.Contains( 'Terrain' ) || hitCollisionsGroups.Contains( 'Static' ) || hitCollisionsGroups.Contains( 'Water' ) || hitCollisionsGroups.Contains( 'Foliage' ) )
		{
			DealDamageProj();
		}
		
		FactsAdd("Stealth_shouldReactToSpellsProjectile",, 1 );
	}
	
	function DealDamageProj()
	{
		var ent 				: CEntity;
		var damageAreaEntity 	: CDamageAreaEntity;
		var entities	 		: array<CGameplayEntity>;
		var i					: int;
		var surface				: CGameplayFXSurfacePost;
		
		FindGameplayEntitiesInSphere( entities, GetWorldPosition(), range, 100 );
		for( i = 0; i < entities.Size(); i += 1 )
		{
			DealDamageToVictimProj( entities[i] );
		}
		StopProjectile();
		StopAllEffects();
		PlayEffect('explosion');
		
		DestroyAfter(10);
	}
	
	function DealDamageToVictimProj( victim : CGameplayEntity )
	{
		var action 								: W3DamageAction;
		var victimtarget						: CActor;
		
		victim.OnIgniHit( NULL );
		victimtarget = (CActor)victim;
		if ( victimtarget && victimtarget != thePlayer && spells_checkAttitude( victimtarget ) && victimtarget.IsAlive() ) 
		{
			damage = get_damage_value_for_projectile( victimtarget, spellpower_final );
			if ( !HasTag('spells_from_sign') )
			{
				damage += damage * get_manual_aiming_dmg_mod();	  
			}
			//theGame.witcherLog.AddMessage("DAMAGE ORIGINAL " + damage );
			if ( VecDistance2D( this.GetWorldPosition(), victim.GetWorldPosition() ) > 0.5 )
			{
				damage -= damage * VecDistance2D( this.GetWorldPosition(), victim.GetWorldPosition() ) * 0.1;
			}
			//theGame.witcherLog.AddMessage("DAMAGE ACTUAL " + damage );
			
			action = new W3DamageAction in theGame.damageMgr;
			action.Initialize(thePlayer,victimtarget,this,thePlayer.GetName(),EHRT_Heavy,CPS_Undefined,false, false, true, false );
			action.SetProcessBuffsIfNoDamage(true);
			action.SetCanPlayHitParticle(false);
			
			action.AddDamage( theGame.params.DAMAGE_NAME_FIRE, sp_fire_dmg_mod() * damage );
			if ( RandF() <=0.25 )
			{
				action.AddEffectInfo( EET_Burning, 2 );
				//theGame.witcherLog.AddMessage("DURATION " + MaxF( 3, MinF( 8, spellpower_final*3 ) ) );
			}
			
			if ( spells_can_dismember( victimtarget ) )
			{
				action.SetForceExplosionDismemberment();
			}
			
			theGame.damageMgr.ProcessAction( action );
			delete action;
		}
		victims.PushBack(victim);
	}
}


class W3BlackFireball extends CProjectileTrajectory
{
	var damage 						: Float; 
	var effect						: CEntity;
	var spellpower 					: SAbilityAttributeValue;
	var ghpois						: SCustomEffectParams;
	var victims						: array<CGameplayEntity>;
	var spellpower_final			: float;
	var comp						: CMeshComponent;
	var range						: float;
	
	event OnSpawned( spawnData : SEntitySpawnData )
	{
		comp = (CMeshComponent)this.GetComponentByClassName('CMeshComponent');
		comp.SetScale( Vector ( 0.f, 0.f, 0.f ) );
	}
	
	event OnProjectileInit()
	{
		if ( HasTag('spells_from_sign') )
		{
			spellpower_final = GetMagicVigil().get_magic_spellpower();
			//theGame.witcherLog.AddMessage("SPELL POWER = " + (string)spellpower_final + "HAS TAG" + (string)HasTag('spells_from_sign') );
		}
		else
		{
			spellpower_final = get_spellpower_spells( true );
			//theGame.witcherLog.AddMessage("SPELL POWER = " + (string)spellpower_final );
		}
		
		GetMagicVigil().set_magic_spellpower( spellpower_final );
		
		range = 3;
	}
	
	event OnProjectileCollision( pos, normal : Vector, collidingComponent : CComponent, hitCollisionsGroups : array< name >, actorIndex : int, shapeIndex : int )
	{
		if ( IsStopped() )
		{
			return true;
		}
		
		if(collidingComponent)
			victim = (CGameplayEntity)collidingComponent.GetEntity();
		else
			victim = NULL;

		
		if ( victim && victim.IsAlive() && !victims.Contains(victim) && victim != thePlayer )
		{
			DealDamageProj();
		}
		else if ( hitCollisionsGroups.Contains( 'Terrain' ) || hitCollisionsGroups.Contains( 'Static' ) || hitCollisionsGroups.Contains( 'Water' ) || hitCollisionsGroups.Contains( 'Foliage' ) )
		{
			DealDamageProj();
		}
		
		FactsAdd("Stealth_shouldReactToSpellsProjectile",, 1 );
	}
	
	function DealDamageProj()
	{
		var ent 				: CEntity;
		var damageAreaEntity 	: CDamageAreaEntity;
		var entities	 		: array<CGameplayEntity>;
		var i					: int;
		var surface				: CGameplayFXSurfacePost;
		
		FindGameplayEntitiesInSphere( entities, GetWorldPosition(), range, 100 );
		for( i = 0; i < entities.Size(); i += 1 )
		{
			DealDamageToVictimProj( entities[i] );
		}
		StopProjectile();
		StopAllEffects();
		PlayEffect('venom_hit');
		
		DestroyAfter(10);
	}
	
	function DealDamageToVictimProj( victim : CGameplayEntity )
	{
		var action 								: W3DamageAction;
		var victimtarget						: CActor;
		
		victimtarget = (CActor)victim;
		if ( victimtarget && victimtarget != thePlayer && spells_checkAttitude( victimtarget ) && victimtarget.IsAlive() ) 
		{
			damage = get_damage_value_for_projectile( victimtarget, spellpower_final );
			if ( !HasTag('spells_from_sign') )
			{
				damage += damage * get_manual_aiming_dmg_mod();	  
			}
			//theGame.witcherLog.AddMessage("DAMAGE ORIGINAL " + damage );
			if ( VecDistance2D( this.GetWorldPosition(), victim.GetWorldPosition() ) > 0.5 )
			{
				damage -= damage * VecDistance2D( this.GetWorldPosition(), victim.GetWorldPosition() ) * 0.1;
			}
			//theGame.witcherLog.AddMessage("DAMAGE ACTUAL " + damage );
			
			action = new W3DamageAction in theGame.damageMgr;
			action.Initialize(thePlayer,victimtarget,this,thePlayer.GetName(),EHRT_Heavy,CPS_Undefined,false, false, true, false );
			action.SetProcessBuffsIfNoDamage(true);
			action.SetCanPlayHitParticle(false);
		
			action.AddDamage( theGame.params.DAMAGE_NAME_FIRE, sp_fire_dmg_mod() * damage * 0.6 );
			action.AddDamage( theGame.params.DAMAGE_NAME_ELEMENTAL, sp_elem_dmg_mod() * damage * 0.6 );
			action.AddEffectInfo( EET_SpellsSlowDownAverage, MaxF( 3, MinF( 8, spellpower_final*3 ) ) );
			//theGame.witcherLog.AddMessage("DURATION " + MaxF( 3, MinF( 8, spellpower_final*3 ) ) );
			
			if ( spells_can_dismember( victimtarget ) )
			{
				action.SetForceExplosionDismemberment();
			}
			
			theGame.damageMgr.ProcessAction( action );
			delete action;
			
			effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().BlackFireSpells.black_fire_effects, true, victimtarget );
			effect.PlayEffect( 'black_flame' );			
			effect.DestroyAfter(3);
			
		}
		victims.PushBack(victim);
	}
}

class W3GreatSwampDummy extends CProjectileTrajectory
{
	var fxEntity 						: CEntity;
	var comp 							: CEffectDummyComponent;
	var position 						: Vector;
	var position_0						: Vector;
	var position_1						: Vector;
	var outPosition						: Vector;
	var outNormal						: Vector;
	var position_init					: Vector;
	var i								: Int;
	var burn_ground						: CEntity;
	var temp							: string;
	var rotation 						: EulerAngles;
	var effect_name 					: name;
	var entities						: array<CGameplayEntity>;
	var entities_col					: array<CGameplayEntity>;
	var target 							: CActor;
	var targets 						: array<CActor>;
	var damage_action					: W3DamageAction;
	var damage_value					: float;
	var effect_entity					: CEntity;
	
	
	event OnSpawned( spawnData : SEntitySpawnData )
	{
		//PlayEffect( 'fire' );
		
		rotation = thePlayer.GetWorldRotation();
		rotation.Yaw += 90;
		
		position_0 = GetMagicVigil().Spells_get_hand_pos();
		position_1 = GetMagicVigil().Spells_get_hand_aim();

		AddTimer('effect_sparks', 0.3 );
		
		AddTimer('check_for_targets_fire_cone', 0.01, true );
	}
	
	
	timer function effect_sparks ( dt : float, optional id : int)
	{
		var z : float;
		
		temp = "dlc\magicspellsrev\data\entities\great_swamp.w2ent";
		effect_name = 'great_swamp_burn_ground';
	
		for(z = 1; z <= 10; z += 2.9 )   
		{
			burn_ground = theGame.CreateEntity( getQSSpawner().GreatSwampSpells.great_swamp, position_0 + position_1 * z, rotation );
			burn_ground.PlayEffect( effect_name );
			burn_ground.DestroyAfter(5);	
		}
	}
	
	timer function check_for_targets_fire_cone ( dt : float, optional id : int)
	{
		FindGameplayEntitiesInCone( entities, GetWorldPosition() + GetWorldForward() * 3, VecHeading( GetWorldForward() * -1 ), 180, 4, 100 );
		if ( entities.Size() >0 )
		{
			for( i = 0; i < entities.Size(); i += 1 )
			{
				if ( !entities_col.Contains( entities[i] ) && !entities[i].HasTag('spells_custom_projs') )
				{
					entities_col.PushBack( entities[i] );
					
					target = (CActor)entities[i];
					if ( target && target != thePlayer && spells_checkAttitude( target ) && target.IsAlive() )
					{
						damage_value = get_damage_value_for_cone_far( target, GetMagicVigil().get_magic_spellpower() );
					
						damage_action =  new W3DamageAction in this;
						damage_action.Initialize(thePlayer,target,this,thePlayer.GetName()+"_sign",EHRT_None,CPS_Undefined,false, false, true, false );
						damage_action.SetProcessBuffsIfNoDamage(true);
						damage_action.SetHitEffect('');
						damage_action.SetHitEffect('', true );
						damage_action.SetHitEffect('', false, true);
						damage_action.SetHitEffect('', true, true);
						damage_action.SetHitReactionType(EHRT_Heavy);
						damage_action.SetHitAnimationPlayType(EAHA_Default);
						
						if ( RandF() <=0.5 )
						{
							damage_action.AddEffectInfo( EET_Poison, 4 );
							//theGame.witcherLog.AddMessage("DURATION " + MaxF( 3, MinF( 8, spellpower_final*3 ) ) );
						}
						
						damage_action.AddDamage(theGame.params.DAMAGE_NAME_FIRE, sp_fire_dmg_mod() * damage_value * 0.6 );
						damage_action.AddDamage(theGame.params.DAMAGE_NAME_POISON, sp_pois_dmg_mod() * damage_value * 0.6 );
						
						effect_entity = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.great_swamp_effects, true, target );
						effect_entity.PlayEffect( 'flame_from_cone' );
						effect_entity.DestroyAfter(5);
						
						if ( spells_can_dismember( target ) )
						{
							damage_action.SetForceExplosionDismemberment();
						}
						
						theGame.damageMgr.ProcessAction( damage_action );
						delete damage_action;
					}
				}
			}
		}
	}
	
	event OnRangeReached()
	{
		StopProjectile();
		StopEffect('fire');
		RemoveTimer('check_for_targets_fire_cone');
	}
}


class W3GreatSwampVenom extends CProjectileTrajectory
{
	var damage 						: Float; 
	var effect						: CEntity;
	var spellpower 					: SAbilityAttributeValue;
	var ghpois						: SCustomEffectParams;
	var victims						: array<CGameplayEntity>;
	var spellpower_final			: float;
	var comp						: CMeshComponent;
	
	event OnSpawned( spawnData : SEntitySpawnData )
	{
		comp = (CMeshComponent)this.GetComponentByClassName('CMeshComponent');
		comp.SetScale( Vector ( 0.f, 0.f, 0.f ) );
	}
	
	event OnProjectileInit()
	{
		if ( HasTag('spells_from_sign') )
		{
			spellpower_final = GetMagicVigil().get_magic_spellpower();
			//theGame.witcherLog.AddMessage("SPELL POWER = " + (string)spellpower_final + "HAS TAG" + (string)HasTag('spells_from_sign') );
		}
		else
		{
			spellpower_final = get_spellpower_spells( true );
			//theGame.witcherLog.AddMessage("SPELL POWER = " + (string)spellpower_final );
		}
		
		GetMagicVigil().set_magic_spellpower( spellpower_final );
		
		//SoundEvent("magic_sorceress_vfx_fireball_fire_fx_loop_start");
		SoundEvent("monster_scolopendromorph_combat_venom_flyby");
		SoundEvent("monster_scolopendromorph_combat_venom_projectile_LP");
		
	}
	
	event OnProjectileCollision( pos, normal : Vector, collidingComponent : CComponent, hitCollisionsGroups : array< name >, actorIndex : int, shapeIndex : int )
	{
		if ( IsStopped() )
		{
			return true;
		}
		
		if(collidingComponent)
			victim = (CGameplayEntity)collidingComponent.GetEntity();
		else
			victim = NULL;

		
		if ( victim && victim.IsAlive() && !victims.Contains(victim) && victim != thePlayer )
		{
			StopVenom();
			DealDamageToVictimProj( victim );
		}
		else
		if ( hitCollisionsGroups.Contains( 'Terrain' ) || hitCollisionsGroups.Contains( 'Static' ) || hitCollisionsGroups.Contains( 'Water' ) || hitCollisionsGroups.Contains( 'Foliage' ) )
		{
			StopVenom();
		}
		
		FactsAdd("Stealth_shouldReactToSpellsProjectile",, 1 );
	}
	
	function StopVenom()
	{
		var ent 				: CEntity;
		var damageAreaEntity 	: CDamageAreaEntity;
		var entities	 		: array<CGameplayEntity>;
		var i					: int;
		var surface				: CGameplayFXSurfacePost;
		var area				: SpellsPoisonArea;
		var pos 				: Vector;
		
		SoundEvent("monster_scolopendromorph_combat_venom_hit");
		//SoundEvent("magic_sorceress_vfx_fireball_fire_fx_loop_stop");
		SoundEvent("monster_scolopendromorph_combat_venom_projectile_LP_stop");
		
		StopProjectile();
		StopAllEffects();
		PlayEffect('venom_hit');
		
		pos = GetWorldPosition();
		area = (SpellsPoisonArea)theGame.CreateEntity( getQSSpawner().GreatSwampSpells.great_swamp_poison_area, TraceFloor(pos)  );
		area.AddTimer('destroy_poison_area', 5);
		
		DestroyAfter(10);
	}
	
	function DealDamageToVictimProj( victim : CGameplayEntity )
	{
		var action 								: W3DamageAction;
		var victimtarget						: CActor;
		var text								: string;
		var i									: int;
		var tags								: array< name >;
		
		victimtarget = (CActor)victim;
		if ( victimtarget && victimtarget != thePlayer && spells_checkAttitude( victimtarget ) && victimtarget.IsAlive() ) 
		{
			damage = get_damage_value_for_projectile( victimtarget, spellpower_final );
			if ( !HasTag('spells_from_sign') )
			{
				damage += damage * get_manual_aiming_dmg_mod();	  
			}
			
			action = new W3DamageAction in theGame.damageMgr;
			action.Initialize(thePlayer,victimtarget,this,thePlayer.GetName(),EHRT_Heavy,CPS_Undefined,false, false, true, false );
			action.SetProcessBuffsIfNoDamage(true);
			action.SetCanPlayHitParticle(false);
		
			action.AddDamage( theGame.params.DAMAGE_NAME_POISON, sp_pois_dmg_mod() * damage );
			action.AddEffectInfo( EET_Poison, MaxF( 3, MinF( 8, spellpower_final*3 ) ) );
			//theGame.witcherLog.AddMessage("DURATION " + MaxF( 3, MinF( 8, spellpower_final*3 ) ) );
			
			/*
			if ( spells_can_dismember( victimtarget ) )
			{
				action.SetForceExplosionDismemberment();
			}
			*/
			
			if( !victimtarget.HasTag('m_spells_acid_red_1') ) { victimtarget.AddTag('m_spells_acid_red_1'); }
			else
			if( !victimtarget.HasTag('m_spells_acid_red_2') ) { victimtarget.AddTag('m_spells_acid_red_2'); }
			else
			if( !victimtarget.HasTag('m_spells_acid_red_3') ) { victimtarget.AddTag('m_spells_acid_red_3'); }
			else
			if( !victimtarget.HasTag('m_spells_acid_red_4') ) { victimtarget.AddTag('m_spells_acid_red_4'); }
			else
			if( !victimtarget.HasTag('m_spells_acid_red_5') ) { victimtarget.AddTag('m_spells_acid_red_5'); }
			else
			if( !victimtarget.HasTag('m_spells_acid_red_6') ) { victimtarget.AddTag('m_spells_acid_red_6'); }
			else
			if( !victimtarget.HasTag('m_spells_acid_red_7') ) { victimtarget.AddTag('m_spells_acid_red_7'); }
			else
			if( !victimtarget.HasTag('m_spells_acid_red_8') ) { victimtarget.AddTag('m_spells_acid_red_8'); }
			
			/*
			tags = victimtarget.GetTags();
			for ( i = 0; i <= tags.Size(); i+=1 )
			{
				text += "<br/>";
				text += tags[i];
			}
			theGame.GetGuiManager().ShowNotification( text, 10000 );
			*/
			
			theGame.damageMgr.ProcessAction( action );
			delete action;
		}
		victims.PushBack(victim);
	}
}


class W3MeteorFireSpells extends CProjectileTrajectory
{
	editable var explosionRadius 		: float;
	editable var markerEntityTemplate	: CEntityTemplate;
	editable var destroyMarkerAfter		: float;

	var markerEntity 			: CEntity;
	var victimtarget			: CActor;
	var collidedEntities		: array<CGameplayEntity>;
	var active					: bool;
	
	
	default explosionRadius = 3;
	default destroyMarkerAfter = 2.f;
	
	event OnSpawned( spawnData : SEntitySpawnData )
	{
		active = true;
	}
	
	event OnProjectileCollision( pos, normal : Vector, collidingComponent : CComponent, hitCollisionsGroups : array< name >, actorIndex : int, shapeIndex : int )
	{
		if ( IsStopped() || !active )
		{
			return true;
		}
		
		if(collidingComponent)
			victim = (CGameplayEntity)collidingComponent.GetEntity();
		else
			victim = NULL;

		
		if ( victim && victim.IsAlive() && victim != thePlayer )
		{
			Explode_met_spells();
		}
		else
		if ( hitCollisionsGroups.Contains( 'Terrain' ) || hitCollisionsGroups.Contains( 'Water' ) || hitCollisionsGroups.Contains( 'Static' ) )
		{
			Explode_met_spells();
		}
		
		FactsAdd("Stealth_shouldReactToSpellsProjectile",, 1 );
	}
	
	protected function Explode_met_spells()
	{
		var entities 		: array<CGameplayEntity>;
		var i				: int;
		
		active = false;
		
		//FindGameplayEntitiesInCylinder( entities, this.GetWorldPosition(), explosionRadius, 2.f, 99 );
		FindGameplayEntitiesInRange( entities, this, explosionRadius, 1000 );	
		entities.Remove( this );
		for( i = 0; i < entities.Size(); i += 1 )
		{
			if ( !collidedEntities.Contains( entities[i] ) )
			{
				if ( !entities[i].HasTag('spells_custom_projs') )
				{
					entities[i].OnIgniHit( NULL );
				}
			
				collidedEntities.PushBack( entities[i] );
				victimtarget = (CActor)entities[i];
				if ( victimtarget && ( victimtarget == thePlayer || spells_checkAttitude( victimtarget ) ) && victimtarget.IsAlive() )
				{
					DealDamageToVictim_meteor_spells ( victimtarget );
				}
			}
		}
		
		StopAllEffects();
		PlayEffect( 'explosion' );
		
		DestroyAfter(10);
		
		GCameraShake( 2, 5, GetWorldPosition() );
	}
	
	protected function DealDamageToVictim_meteor_spells( victim : CActor )
	{
		var action 					: W3DamageAction;
		var damage_value			: float;
		
		damage_value = get_damage_value_for_meteors( victim, get_spellpower_spells( true ) );
		
		action = new W3DamageAction in theGame;
		action.Initialize( thePlayer,victim,this,thePlayer.GetName()+"_sign",EHRT_Light,CPS_Undefined,false,false,true,false);
		action.SetProcessBuffsIfNoDamage(true);
		action.AddDamage(theGame.params.DAMAGE_NAME_FIRE, sp_fire_dmg_mod() * damage_value );
		if ( victim != thePlayer )
		{
			if ( RandF() <=0.25 )
			{
				action.AddEffectInfo( EET_Burning, 2 );
				//theGame.witcherLog.AddMessage("DURATION " + MaxF( 3, MinF( 8, spellpower_final*3 ) ) );
			}
		}
		else
		{
			action.SetHitAnimationPlayType( EAHA_ForceYes );
		}
		action.SetCanPlayHitParticle(false);
		
		if ( spells_can_dismember( victim ) )
		{
			action.SetForceExplosionDismemberment();
		}
		
		theGame.damageMgr.ProcessAction( action );
		delete action;
	}
}

class W3MeteorFrostSpells extends CProjectileTrajectory
{
	editable var explosionRadius 		: float;
	editable var markerEntityTemplate	: CEntityTemplate;
	editable var destroyMarkerAfter		: float;

	var markerEntity 			: CEntity;
	var victimtarget			: CActor;
	var collidedEntities		: array<CGameplayEntity>;
	var active 					: bool;
	
	
	default explosionRadius = 3;
	default destroyMarkerAfter = 2.f;
	
	event OnSpawned( spawnData : SEntitySpawnData )
	{
		active = true;
	}
	
	event OnProjectileCollision( pos, normal : Vector, collidingComponent : CComponent, hitCollisionsGroups : array< name >, actorIndex : int, shapeIndex : int )
	{
		if ( IsStopped() || !active )
		{
			return true;
		}
		
		if(collidingComponent)
			victim = (CGameplayEntity)collidingComponent.GetEntity();
		else
			victim = NULL;

		
		if ( victim && victim.IsAlive() && victim != thePlayer )
		{
			Explode_met_spells();
		}
		else
		if ( hitCollisionsGroups.Contains( 'Terrain' ) || hitCollisionsGroups.Contains( 'Water' ) || hitCollisionsGroups.Contains( 'Static' ) )
		{
			Explode_met_spells();
		}
		
		FactsAdd("Stealth_shouldReactToSpellsProjectile",, 1 );
	}
	
	protected function Explode_met_spells()
	{
		var entities 		: array<CGameplayEntity>;
		var i				: int;
		
		active = false;
		
		//FindGameplayEntitiesInCylinder( entities, this.GetWorldPosition(), explosionRadius, 2.f, 99 ,'',FLAG_ExcludeTarget, this );
		FindGameplayEntitiesInRange( entities, this, explosionRadius, 1000 );	
		entities.Remove( this );
		for( i = 0; i < entities.Size(); i += 1 )
		{
			if ( !collidedEntities.Contains( entities[i] ) )
			{
				if ( !entities[i].HasTag('spells_custom_projs') )
				{
					entities[i].OnAardHit( NULL );
				}
			
				collidedEntities.PushBack( entities[i] );
				victimtarget = (CActor)entities[i];
				if ( victimtarget && ( victimtarget == thePlayer || spells_checkAttitude( victimtarget ) ) && victimtarget.IsAlive() )
				{
					DealDamageToVictim_meteor_spells ( victimtarget );
				}
			}
		}

		StopAllEffects();
		PlayEffect( 'explosion' );
		DestroyAfter(10);
		
		GCameraShake( 2, 5, GetWorldPosition() );
	}
	
	protected function DealDamageToVictim_meteor_spells( victim : CActor )
	{
		var action 					: W3DamageAction;
		var damage_value			: float;
		
		damage_value = get_damage_value_for_meteors( victim, get_spellpower_spells( true ) );
		
		action = new W3DamageAction in theGame;
		action.Initialize( thePlayer,victim,this,thePlayer.GetName()+"_sign",EHRT_Light,CPS_Undefined,false,false,true,false);
		action.SetProcessBuffsIfNoDamage(true);
		action.AddDamage(theGame.params.DAMAGE_NAME_FROST, sp_frost_dmg_mod() * damage_value );
		
		if ( victim != thePlayer )
		{
			if( RandF() <= 0.25 )
			{
				action.AddEffectInfo( EET_Frozen, 3 );
			}
			else
			{
				action.AddEffectInfo( EET_SlowdownFrost, 5 );
			}
		}
		else
		{
			action.SetHitAnimationPlayType( EAHA_ForceYes );
		}
		
		action.SetCanPlayHitParticle(false);
		
		if ( spells_can_dismember( victim ) )
		{
			action.SetForceExplosionDismemberment();
		}
		
		theGame.damageMgr.ProcessAction( action );
		delete action;
	}
}

class W3IceBlastSpell extends CGameplayEntity
{
	editable var explodeAfter : float;
	editable var damageRadius : float;
	editable var damageVal : float;
	editable var effectDuration : float;
	
	var meshComp : CMeshComponent;
	var destructionComp	: CDestructionSystemComponent;
	var entitiesInRange : array< CGameplayEntity >;
	
	default explodeAfter = 2.0;
	default damageRadius = 3;
	default damageVal = 50;
	default effectDuration = 4.0;
	
	event OnSpawned( spawnData : SEntitySpawnData )
	{
		destructionComp = (CDestructionSystemComponent)GetComponentByClassName( 'CDestructionSystemComponent' );
		meshComp = (CMeshComponent)GetComponentByClassName( 'CMeshComponent' );
		if( meshComp )
		{
			meshComp.SetVisible( false );
		}
	}
	
	public function Appear()
	{
		meshComp.SetVisible( true );
		PlayEffect( 'tell' );
		AddTimer( 'Explode', explodeAfter );
		DestroyAfter( explodeAfter + 5.0 );
		
		pull();
	}
	
	function pull()
	{
		var actors				: array< CActor >;
		var i 					: int;
	
		var actor               	: CActor;
		
		var ticket 				: SMovementAdjustmentRequestTicket;
		var movementAdjustor		: CMovementAdjustor;
		var movingAgent			: CMovingAgentComponent;
	
		actors = GetActorsInRange( this, 20, , , true );
		for( i = 0; i < actors.Size(); i += 1 )
		{	
			actor = (CActor)actors[i];
			if ( spells_checkAttitude( actor ) )
			{
				movingAgent = actor.GetMovingAgentComponent();
				movementAdjustor = actor.GetMovingAgentComponent().GetMovementAdjustor();;
				ticket = movementAdjustor.CreateNewRequest( 'vacuum_blast');
				movementAdjustor.MaxRotationAdjustmentSpeed( ticket, 11 );
				movementAdjustor.MaxLocationAdjustmentSpeed( ticket, 11 );
				movementAdjustor.AdjustLocationVertically( ticket, true );
				movementAdjustor.Continuous( ticket );
				movementAdjustor.KeepActiveFor( ticket, 1.8 );
				movementAdjustor.BlendIn( ticket, 1.8 );
				movementAdjustor.SlideTowards( ticket, this );
				//if( VecDistance( actor.GetWorldPosition(), this.GetWorldPosition() ) <= 0.3 ){	movementAdjustor.Cancel( ticket ); 	 }
			}
		}
		
		//gravity( false );
	}
	
	timer function Explode( deltaTime : float, optional id : int )
	{
		var damage : W3DamageAction;
		var i : int;
		var actor : CActor;

		StopEffect( 'appear' );
		PlayEffect( 'appear' );
		StopAllEffects();
		PlayEffect( 'explosion' );
		meshComp.SetVisible( false );
		
		GCameraShake( 0.5, true, GetWorldPosition(), 20.0f );
		
		theGame.GetSurfacePostFX().AddSurfacePostFXGroup( TraceFloor( GetWorldPosition() ), 0.3f, 7, 1.f, 20.f, 0);

		FindGameplayEntitiesInRange( entitiesInRange, this, damageRadius, 1000 );	
		entitiesInRange.Remove( this );
		for( i = 0; i < entitiesInRange.Size(); i += 1 )
		{
			if ( !entitiesInRange[i].HasTag('spells_custom_projs') )
			{
				entitiesInRange[i].OnAardHit( NULL );
			}
		
			actor = (CActor)entitiesInRange[i];
			if( actor && ( actor == thePlayer || spells_checkAttitude( actor ) ) && actor.IsAlive() )
			{
				damageVal = get_damage_value_for_iceblast( actor, get_spellpower_spells( true ) );
			
				damage = new W3DamageAction in this;
				damage.Initialize( thePlayer, actor, this, thePlayer.GetName()+"_sign", EHRT_Heavy, CPS_Undefined, false, false, true, false );
				damage.SetProcessBuffsIfNoDamage(true);
				damage.AddDamage( theGame.params.DAMAGE_NAME_FROST, sp_frost_dmg_mod() * damageVal );
				
				if ( actor != thePlayer )
				{
					if( RandF() <= 0.25 )
					{
						damage.AddEffectInfo( EET_Frozen, 3 );
					}
					else
					{
						damage.AddEffectInfo( EET_SlowdownFrost, 5 );
					}
				}
				else
				{
					damage.SetHitAnimationPlayType( EAHA_ForceYes );
				}
			
				if ( spells_can_dismember( actor ) )
				{
					damage.SetForceExplosionDismemberment();
				}
			
				theGame.damageMgr.ProcessAction( damage );
				delete damage;
			}
		}
	}
}

class W3QuilegMeteor extends CProjectileTrajectory
{
	var damage 						: Float; 
	var gheff						: CEntity;
	var spellpower 					: SAbilityAttributeValue;
	var ghpois						: SCustomEffectParams;
	var victims						: array<CGameplayEntity>;
	var spellpower_final			: float;
	var comp						: CMeshComponent;
	
	event OnSpawned( spawnData : SEntitySpawnData )
	{
		PlayEffect('venom');
	}
	
	event OnProjectileInit()
	{
		if ( HasTag('spells_from_sign') )
		{
			spellpower_final = GetMagicVigil().get_magic_spellpower();
			//theGame.witcherLog.AddMessage("SPELL POWER = " + (string)spellpower_final + "HAS TAG" + (string)HasTag('spells_from_sign') );
		}
		else
		{
			spellpower_final = get_spellpower_spells( true );
			//theGame.witcherLog.AddMessage("SPELL POWER = " + (string)spellpower_final );
		}
	}
	
	event OnProjectileCollision( pos, normal : Vector, collidingComponent : CComponent, hitCollisionsGroups : array< name >, actorIndex : int, shapeIndex : int )
	{
		if ( IsStopped() )
		{
			return true;
		}
		
		if(collidingComponent)
			victim = (CGameplayEntity)collidingComponent.GetEntity();
		else
			victim = NULL;

		
		if ( victim && victim.IsAlive() && !victims.Contains(victim) && victim != thePlayer )
		{
			DealDamageProj();
		}
		else if ( hitCollisionsGroups.Contains( 'Terrain' ) || hitCollisionsGroups.Contains( 'Static' ) || hitCollisionsGroups.Contains( 'Water' ) || hitCollisionsGroups.Contains( 'Foliage' ) )
		{
			DealDamageProj();
		}
		
		FactsAdd("Stealth_shouldReactToSpellsProjectile",, 1 );
	}
	
	function DealDamageProj()
	{
		var ent 				: CEntity;
		var damageAreaEntity 	: CDamageAreaEntity;
		var entities	 		: array<CGameplayEntity>;
		var i					: int;
		var surface				: CGameplayFXSurfacePost;
		
		FindGameplayEntitiesInSphere( entities, GetWorldPosition(), 2.5, 100 );
		for( i = 0; i < entities.Size(); i += 1 )
		{
			DealDamageToVictimProj( entities[i] );
		}
		StopProjectile();
		StopAllEffects();
		PlayEffect('venom_hit');
		
		DestroyAfter(10);
	}
	
	function DealDamageToVictimProj( victim : CGameplayEntity )
	{
		var action 								: W3DamageAction;
		var victimtarget						: CActor;
		
		victim.OnIgniHit( NULL );
		victimtarget = (CActor)victim;
		
		if ( victimtarget && ( victimtarget == thePlayer || spells_checkAttitude( victimtarget ) ) && victimtarget.IsAlive() )
		{
			damage = get_damage_value_for_quilegmet( victimtarget, spellpower_final );
			
			action = new W3DamageAction in theGame.damageMgr;
			action.Initialize(thePlayer,victimtarget,this,thePlayer.GetName(),EHRT_Heavy,CPS_Undefined,false, false, true, false );
			action.SetProcessBuffsIfNoDamage(true);
			action.SetCanPlayHitParticle(false);
			
			action.AddDamage( theGame.params.DAMAGE_NAME_FIRE, sp_fire_dmg_mod() * damage );
			if ( victimtarget != thePlayer )
			{
				if ( RandF() <=0.25 )
				{
					action.AddEffectInfo( EET_Burning, 2 );
					//theGame.witcherLog.AddMessage("DURATION " + MaxF( 3, MinF( 8, spellpower_final*3 ) ) );
				}
			}
			else
			{
				action.SetHitAnimationPlayType( EAHA_ForceYes );
			}
			if ( spells_can_dismember( victimtarget ) )
			{
				action.SetForceExplosionDismemberment();
			}
			
			theGame.damageMgr.ProcessAction( action );
			delete action;
		}
		victims.PushBack(victim);
	}
}

class W3SunSpear extends CProjectileTrajectory
{
	var damage 						: Float; 
	var effect						: CEntity;
	var spellpower 					: SAbilityAttributeValue;
	var ghpois						: SCustomEffectParams;
	var victims						: array<CGameplayEntity>;
	var spellpower_final			: float;
	var comp						: CMeshComponent;
	var range						: float;
	
	event OnSpawned( spawnData : SEntitySpawnData )
	{
		SoundEvent("magic_sorceress_vfx_fireball_fire_fx_loop_start");
		comp = (CMeshComponent)this.GetComponentByClassName('CMeshComponent');
		comp.SetScale( Vector ( 0.f, 0.f, 0.f ) );
	}
	
	event OnProjectileInit()
	{
		if ( HasTag('spells_from_sign') )
		{
			spellpower_final = GetMagicVigil().get_magic_spellpower();
			//theGame.witcherLog.AddMessage("SPELL POWER = " + (string)spellpower_final + "HAS TAG" + (string)HasTag('spells_from_sign') );
		}
		else
		{
			spellpower_final = get_spellpower_spells( true );
			//theGame.witcherLog.AddMessage("SPELL POWER = " + (string)spellpower_final );
			//theGame.witcherLog.AddMessage("MANUAL AIMING   "  );
		}
		
		range = 3;
		
		AddTimer('repeatEffect', 0.025, true );
	}
	timer function repeatEffect( dt : float, optional id : int)
	{
		PlayEffect('appear_blink_hit');
	}
	
	event OnProjectileCollision( pos, normal : Vector, collidingComponent : CComponent, hitCollisionsGroups : array< name >, actorIndex : int, shapeIndex : int )
	{
		if ( IsStopped() )
		{
			return true;
		}
		
		if(collidingComponent)
			victim = (CGameplayEntity)collidingComponent.GetEntity();
		else
			victim = NULL;

		
		if ( victim && victim.IsAlive() && !victims.Contains(victim) && victim != thePlayer )
		{
			DealDamageProj();
		}
		else if ( hitCollisionsGroups.Contains( 'Terrain' ) || hitCollisionsGroups.Contains( 'Static' ) || hitCollisionsGroups.Contains( 'Water' ) || hitCollisionsGroups.Contains( 'Foliage' ) )
		{
			DealDamageProj();
		}
		
		FactsAdd("Stealth_shouldReactToSpellsProjectile",, 1 );
	}
	
	function DealDamageProj()
	{
		var ent 				: CEntity;
		var damageAreaEntity 	: CDamageAreaEntity;
		var entities	 		: array<CGameplayEntity>;
		var i					: int;
		var surface				: CGameplayFXSurfacePost;
		
		FindGameplayEntitiesInSphere( entities, GetWorldPosition(), range, 100 );
		for( i = 0; i < entities.Size(); i += 1 )
		{
			DealDamageToVictimProj( entities[i] );
		}
		StopProjectile();
		StopAllEffects();
		PlayEffect('explode');
		PlayEffect('explode2');
		PlayEffect('explode3');
		SoundEvent("fx_other_lightning_pre_2s");
		SoundEvent('magic_sorceress_vfx_arcane_explode');
		SoundEvent("magic_sorceress_vfx_fireball_fire_fx_loop_stop");
		
		RemoveTimer('repeatEffect');
	}
	
	function DealDamageToVictimProj( victim : CGameplayEntity )
	{
		var action 								: W3DamageAction;
		var victimtarget						: CActor;
		var effect_expl							: CEntity;
		
		victimtarget = (CActor)victim;
		
		if ( victimtarget && victimtarget != thePlayer && spells_checkAttitude( victimtarget ) && victimtarget.IsAlive() ) 
		{
			damage = get_damage_value_for_projectile( victimtarget, spellpower_final );
			
			//theGame.witcherLog.AddMessage("SPELL POWER   = " + (string)spellpower_final );
			
			if ( !HasTag('spells_from_sign') )
			{
				damage += damage * get_manual_aiming_dmg_mod();	  
			}
			//theGame.witcherLog.AddMessage("DAMAGE  = " + (string)damage );
			//theGame.witcherLog.AddMessage("DAMAGE ORIGINAL " + damage );
			if ( VecDistance2D( this.GetWorldPosition(), victim.GetWorldPosition() ) > 0.5 )
			{
				damage -= damage * VecDistance2D( this.GetWorldPosition(), victim.GetWorldPosition() ) * 0.1;
			}
			//theGame.witcherLog.AddMessage("DAMAGE ACTUAL " + damage );
			
			action = new W3DamageAction in theGame.damageMgr;
			action.Initialize(thePlayer,victimtarget,this,thePlayer.GetName(),EHRT_Heavy,CPS_Undefined,false, false, true, false );
			action.SetProcessBuffsIfNoDamage(true);
			action.SetCanPlayHitParticle(false);
			
			action.AddDamage( theGame.params.DAMAGE_NAME_SHOCK, sp_shock_dmg_mod() * damage *0.7 );
			action.AddDamage( theGame.params.DAMAGE_NAME_FIRE, sp_fire_dmg_mod() *  damage *0.5 );
			
			if ( spells_can_dismember( victimtarget ) )
			{
				action.SetForceExplosionDismemberment();
			}
			
			effect_expl = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.explosions, true, victimtarget );
			effect_expl.PlayEffect( 'old_gods_hit' );
			effect_expl.DestroyAfter(5);
			
			theGame.damageMgr.ProcessAction( action );
			delete action;
			
			
		}
		victims.PushBack(victim);
	}
}

statemachine class W3WitchRoot extends CEntity
{
	var range 			: float;
	var actor 			: CActor;
	var testPos			: Vector;
	var actorWasSet		: bool;
	var sound			: CEntity;
	
	event OnSpawned( spawnData : SEntitySpawnData )
	{
		range = 3;
		
		actorWasSet = false;
		
		sound = theGame.CreateEntity( getQSSpawner().CommonSpells.dummy_light_ent, GetWorldPosition() );
		sound.CreateAttachment( this );
		sound.SoundEvent("monster_archespor_combat_bulb_root");
	}
	
	function setTarget( act : CActor, tPos : Vector )
	{
		actor = act;
		testPos = tPos;
		
		if ( actor )
		{
			actorWasSet = true;
		}
		
		GotoState('WitchRoot_state');
		
		AddTimer('destroyRoot', 30 );
	}
	
	timer function destroyRoot ( dt : float, optional id : int)
	{
		GotoState('WitchRoot_stop_state');
	}

	timer function effect ( dt : float, optional id : int)
	{
		PlayEffect('attack_fx1');
	}

	timer function attack ( dt : float, optional id : int)
	{
		var entities	 		: array<CGameplayEntity>;
		var i					: int;
		
		FindGameplayEntitiesInSphere( entities, GetWorldPosition(), range, 100 );
		for( i = 0; i < entities.Size(); i += 1 )
		{
			deal_damage( (CActor)entities[i] );
		}
	}
	
	function deal_damage( victimtarget : CActor )
	{
		var action 			: W3DamageAction;
		var damage 			: float;
		
		if ( victimtarget && ( victimtarget == thePlayer || spells_checkAttitude( victimtarget ) ) && victimtarget.IsAlive() ) 
		{
			damage = get_damage_value_for_projectile( victimtarget, GetMagicVigil().get_magic_spellpower(), true );
			if ( VecDistance2D( this.GetWorldPosition(), victimtarget.GetWorldPosition() ) > 0.5 )
			{
				damage -= damage * VecDistance2D( this.GetWorldPosition(), victimtarget.GetWorldPosition() ) * 0.1;
			}
			
			action = new W3DamageAction in theGame.damageMgr;
			action.Initialize(thePlayer,victimtarget,this,thePlayer.GetName(),EHRT_Heavy,CPS_Undefined,false, false, true, false );
			action.SetProcessBuffsIfNoDamage(true);
			action.SetCanPlayHitParticle( true );
			
			if ( victimtarget == thePlayer )
			{
				damage = damage - ( damage * ( GetMagicVigil().get_magic_spellpower() * get_spellpower_mult() ) );
				action.SetHitAnimationPlayType( EAHA_ForceYes );
			}
			else
			{
				if ( RandF() <=0.3 )
				{
					action.AddEffectInfo( EET_Bleeding, 3 );
				}
				action.AddEffectInfo( EET_LongStagger );
			}

			action.AddDamage( theGame.params.DAMAGE_NAME_ELEMENTAL, sp_elem_dmg_mod() * damage  );
			
			if ( spells_can_dismember( victimtarget ) )
			{
				action.SetForceExplosionDismemberment();
			}
			
			theGame.damageMgr.ProcessAction( action );
			delete action;
		}
	}
	
	event OnDestroyed()
	{
	}
}
struct RootAffectedActors
{
	var actor 			: CActor;
	var appliedTime 	: float;
};
state WitchRoot_state in W3WitchRoot
{
	var pos								: Vector;
	var targetPos						: Vector;
	var currentPos						: Vector;
	var	speed 							: float;
	var distTo							: float;
	var vecTo							: Vector;
	var rotation 						: EulerAngles;
	
	var	normalOscillationSpeed			: float;
	var currentOscillation				: float;
	var normalToTarget					: Vector;
	var direction						: float;
	var normalOscillation				: float;
	var normalOscillationRange			: SRangeF;
	
	var	timestamp						: float;
	
	var actionKn 						: W3DamageAction;
	var entitiesRoot					: array<CGameplayEntity>;
	var i 								: int;
	var affectedActors					: array<RootAffectedActors>;
	var affectedActorsSA				: array<CActor>;
	var affectedActorsTmp				: RootAffectedActors;
	var currentTime						: float;

	event OnEnterState( prevStateName : name )
	{
		targetPos 			= parent.testPos;
		speed 				= 0.5;
		
		normalOscillationRange.min 	= -0.5;
		normalOscillationRange.max 	= 0.5;
		normalOscillationSpeed		= 1;
		
		if ( RandF() > 0.5f)
		{
			normalOscillation = normalOscillationRange.max;
		}
		else 
		{
			normalOscillation = normalOscillationRange.min;
		}
		
		WitchRoot_Process();
	}
	
	entry function WitchRoot_Process()
	{
		while( true )
		{
			moveRoot();
			
			addAffected();
			
			checkAffected();
			
			checkTarget();
			
			Sleep( 0.0001 );
		}
	}
	
	latent function checkTarget()
	{
		if ( parent.actorWasSet )
		{
			if ( parent.actor.GetDistanceFromGround( 2 ) > 1.5f || !parent.actor.IsAlive() )
			{
				parent.GotoState('WitchRoot_stop_state');
			}
		}
	}

	latent function moveRoot()
	{
		if ( parent.actor )
		{
			//targetPos = parent.actor.PredictWorldPosition( 1 );
			targetPos = parent.actor.GetWorldPosition();
		}
		
		currentTime 		= theGame.GetEngineTimeAsSeconds();
	
		currentPos			= parent.GetWorldPosition();
		vecTo 				= targetPos - currentPos;
		rotation 			= VecToRotation( vecTo );
		rotation.Pitch 		= 0.0;
		rotation.Roll 		= 0.0;
		
		distTo = VecDistanceSquared( currentPos, targetPos );
		
		if ( distTo > 0.5*0.5 )
		{
			if ( ( currentTime - timestamp ) > 0.1 )
			{
				timestamp = currentTime;
				parent.PlayEffect('dust');
			}
		
			if ( distTo < 4*4 )
			{
				speed = 10;
			}
			else
			{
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
				direction		= currentOscillation;

				currentPos = currentPos + normalToTarget *  direction;
			}
			
			pos = Spells_TraceFloor_Terrain( InterpTo_V( currentPos, targetPos, theTimer.timeDelta, speed ) );
			
			parent.TeleportWithRotation( pos, rotation );
		}
		else
		{
			WitchRoot_ProcessEnd();
		}
	}
	
	latent function addAffected()
	{
		entitiesRoot.Clear();
		FindGameplayEntitiesInSphere( entitiesRoot, currentPos, 1, 100 );
		for( i = 0; i < entitiesRoot.Size(); i += 1 )
		{
			affectedActorsTmp.actor 		= (CActor)entitiesRoot[i];
			affectedActorsTmp.appliedTime 	= currentTime;
			
			if ( affectedActorsTmp.actor != parent.actor 
				&& !affectedActorsSA.Contains( affectedActorsTmp.actor ) 
				&& !affectedActorsTmp.actor.HasBuff( EET_LongStagger )
				&& spells_checkAttitude( affectedActorsTmp.actor )  )
			{
				affectedActorsSA.PushBack( affectedActorsTmp.actor );
				affectedActors.PushBack( affectedActorsTmp );
			}
		}
	}
	latent function checkAffected()
	{
		for( i = 0; i < affectedActors.Size(); i += 1 )
		{
			if ( ( theGame.GetEngineTimeAsSeconds() - affectedActors[i].appliedTime ) >= 0.2 )
			{
				actionKn = new W3DamageAction in theGame.damageMgr;
				actionKn.Initialize(thePlayer,affectedActors[i].actor,this,thePlayer.GetName(),EHRT_Heavy,CPS_Undefined,false, false, true, false );
				actionKn.SetProcessBuffsIfNoDamage(true);
				actionKn.SetCanPlayHitParticle( false );
				
				actionKn.AddEffectInfo( EET_LongStagger );
				
				theGame.damageMgr.ProcessAction( actionKn );
				delete actionKn;
				
				affectedActorsSA.Remove( affectedActors[i].actor );
				affectedActors.EraseFast( i );
			}
		}
	}
	
	entry function WitchRoot_ProcessEnd()
	{
		parent.sound.Destroy();
		parent.StopAllEffects();
		parent.AddTimer('effect', 0.0 );
		parent.AddTimer('attack', 0.1 );
		parent.DestroyAfter(5);
	}
}
state WitchRoot_stop_state in W3WitchRoot
{
	event OnEnterState( prevStateName : name )
	{
		parent.sound.Destroy();
		parent.StopAllEffects();
		parent.DestroyAfter(5);
	}
}

function Spells_TraceFloor_Terrain( currPosition : Vector ) : Vector
{
	var outPosition, outNormal, tempPosition1, tempPosition2 	: Vector;
	var collisionGroupsNames 									: array<name>;
	
	collisionGroupsNames.PushBack( 'Terrain' );
	
	tempPosition1 = currPosition;
	tempPosition1.Z -= 5;
	
	tempPosition2 = currPosition;
	tempPosition2.Z += 2;
	
	if ( theGame.GetWorld().StaticTrace( tempPosition2, tempPosition1, outPosition, outNormal, collisionGroupsNames ) )
	{
		return outPosition;
	}
	
	return currPosition;
}

class W3SwordYrdenConeDummy extends CProjectileTrajectory
{
	var fxEntity 						: CEntity;
	var comp 							: CEffectDummyComponent;
	var position 						: Vector;
	var position_0						: Vector;
	var position_1						: Vector;
	var outPosition						: Vector;
	var outNormal						: Vector;
	var position_init					: Vector;
	var i								: Int;
	var burn_ground						: CEntity;
	var temp							: string;
	var rotation 						: EulerAngles;
	var effect_name 					: name;
	var entities						: array<CGameplayEntity>;
	var entities_col					: array<CGameplayEntity>;
	var target 							: CActor;
	var targets 						: array<CActor>;
	var damage_action					: W3DamageAction;
	var damage_value					: float;
	var effect_entity					: CEntity;
	var slow 							: SCustomEffectParams;	
	
	event OnSpawned( spawnData : SEntitySpawnData )
	{
		AddTimer('check_for_targets_sword_yrden_cone', 0.01, true );
	}
	
	
	timer function check_for_targets_sword_yrden_cone ( dt : float, optional id : int)
	{
		FindGameplayEntitiesInCone( entities, GetWorldPosition() + GetWorldForward() * 3, VecHeading( GetWorldForward() * -1 ), 180, 4, 100 );
		if ( entities.Size() >0 )
		{
			for( i = 0; i < entities.Size(); i += 1 )
			{
				if ( !entities_col.Contains( entities[i] ) && !entities[i].HasTag('spells_custom_projs') )
				{
					entities_col.PushBack( entities[i] );
					
					target = (CActor)entities[i];
					if ( target && target != thePlayer && spells_checkAttitude( target ) && target.IsAlive() )
					{
					
						slow.effectType = EET_Slowdown;
						slow.creator = thePlayer;
						slow.sourceName = thePlayer.GetName();
						slow.duration = GetMagicVigil().get_magic_spellpower() * 3;
						
						//theGame.witcherLog.AddMessage("duration = " + get_spellpower_spells( false, S_Magic_1 ) * 4 );
						
						slow.customPowerStatValue = GetWitcherPlayer().GetTotalSignSpellPower(S_Magic_3);
						slow.effectValue.valueAdditive = 0.01 + (0.99 - 0.01) * slow.customPowerStatValue.valueMultiplicative / 5;
						slow.effectValue.valueAdditive = ClampF( slow.effectValue.valueAdditive, 0.01, 0.99 );				
						target.AddEffectCustom(slow);
						
						//theGame.witcherLog.AddMessage("Spellpower Final  " + get_spellpower_spells( false, S_Magic_1 ) );
						//theGame.witcherLog.AddMessage("Spellpower Final  " + GetMagicVigil().get_magic_spellpower()   );
						
					
						damage_value = get_damage_value_for_cone_far( target, GetMagicVigil().get_magic_spellpower() );
						damage_value *= get_sword_spells_dmg_mod();
						damage_value += damage_value * get_overall_mult();
						
						damage_action =  new W3DamageAction in this;
						damage_action.Initialize(thePlayer,target,this,thePlayer.GetName()+"_sign",EHRT_Heavy,CPS_Undefined,false, false, true, false );
						damage_action.SetProcessBuffsIfNoDamage(true);
						damage_action.SetCanPlayHitParticle(false);
						damage_action.SetHitAnimationPlayType(EAHA_Default);
						
						damage_action.SetHitEffect('');
						damage_action.SetHitEffect('', true );
						damage_action.SetHitEffect('', false, true);
						damage_action.SetHitEffect('', true, true);
						
						damage_action.AddDamage( theGame.params.DAMAGE_NAME_SHOCK, sp_shock_dmg_mod() * damage_value );
						
						effect_entity = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.sword_ring_small_effects, true, target );
						effect_entity.PlayEffect( 'yrden_shock_cut' );
						effect_entity.DestroyAfter(5);
						target.SoundEvent("sign_yrden_shock_activate");
						
						if ( spells_can_dismember( target ) )
						{
							damage_action.SetForceExplosionDismemberment();
						}
						
						theGame.damageMgr.ProcessAction( damage_action );
						delete damage_action;
					}
				}
			}
		}
	}
	
	event OnRangeReached()
	{
		StopProjectile();
		RemoveTimer('check_for_targets_sword_yrden_cone');
	}
}

class W3SwordAardConeDummy extends CProjectileTrajectory
{
	var fxEntity 						: CEntity;
	var comp 							: CEffectDummyComponent;
	var position 						: Vector;
	var position_0						: Vector;
	var position_1						: Vector;
	var outPosition						: Vector;
	var outNormal						: Vector;
	var position_init					: Vector;
	var i								: Int;
	var burn_ground						: CEntity;
	var temp							: string;
	var rotation 						: EulerAngles;
	var effect_name 					: name;
	var entities						: array<CGameplayEntity>;
	var entities_col					: array<CGameplayEntity>;
	var target 							: CActor;
	var targets 						: array<CActor>;
	var damage_action					: W3DamageAction;
	var damage_value					: float;
	var effect_entity					: CEntity;
	var slow 							: SCustomEffectParams;	
	
	event OnSpawned( spawnData : SEntitySpawnData )
	{
		AddTimer('check_for_targets_sword_aard_cone', 0.01, true );
	}
	
	
	timer function check_for_targets_sword_aard_cone ( dt : float, optional id : int)
	{
		FindGameplayEntitiesInCone( entities, GetWorldPosition() + GetWorldForward() * 3, VecHeading( GetWorldForward() * -1 ), 180, 4, 100 );
		if ( entities.Size() >0 )
		{
			for( i = 0; i < entities.Size(); i += 1 )
			{
				if ( !entities_col.Contains( entities[i] ) && !entities[i].HasTag('spells_custom_projs') )
				{
					entities_col.PushBack( entities[i] );
					
					target = (CActor)entities[i];
					if ( target && target != thePlayer && spells_checkAttitude( target ) && target.IsAlive() )
					{
						damage_value = get_damage_value_for_cone_far( target, GetMagicVigil().get_magic_spellpower() );
						damage_value *= get_sword_spells_dmg_mod();
						damage_value += damage_value * get_overall_mult();
						
						damage_action =  new W3DamageAction in this;
						damage_action.Initialize(thePlayer,target,this,thePlayer.GetName()+"_sign",EHRT_Heavy,CPS_Undefined,false, false, true, false );
						damage_action.SetProcessBuffsIfNoDamage(true);
						damage_action.SetCanPlayHitParticle(false);
						damage_action.SetHitAnimationPlayType(EAHA_Default);
						
						damage_action.SetHitEffect('');
						damage_action.SetHitEffect('', true );
						damage_action.SetHitEffect('', false, true);
						damage_action.SetHitEffect('', true, true);
						
						if( RandF() <= 0.15)
						{	
							damage_action.AddEffectInfo( EET_KnockdownTypeApplicator, 1 );	
						}
						else
						{	
							damage_action.AddEffectInfo( EET_Stagger );	
						}
						
						damage_action.AddDamage( theGame.params.DAMAGE_NAME_FORCE, sp_force_dmg_mod() * damage_value );
						
						effect_entity = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.sword_ring_small_effects, true, target );
						effect_entity.PlayEffect( 'aard_cone_hit' );
						effect_entity.DestroyAfter(5);
						
						if ( spells_can_dismember( target ) )
						{
							damage_action.SetForceExplosionDismemberment();
						}
						
						theGame.damageMgr.ProcessAction( damage_action );
						delete damage_action;
					}
				}
			}
		}
	}
	
	event OnRangeReached()
	{
		StopProjectile();
		RemoveTimer('check_for_targets_sword_aard_cone');
	}
}


class W3MenschfeindYrd extends W3TraceGroundProjectile
{
	var action 				: W3DamageAction;
	var damage 				: float;
	var spellpower_final 	: float;
	var lastpos, pos		: Vector;
	var entities			: array<CGameplayEntity>;
	var i					: int;

	event OnSpawned( spawnData : SEntitySpawnData )
	{	
		spellpower_final = get_spellpower_spells_signs();
	}
	
	event OnProjectileCollision( pos, normal : Vector, collidingComponent : CComponent, hitCollisionsGroups : array< name >, actorIndex : int, shapeIndex : int )
	{
		if ( !isActive || IsStopped() )
		{
			return true;
		}
		
		if(collidingComponent)
			victim = (CGameplayEntity)collidingComponent.GetEntity();
		else
			victim = NULL;
		
		super.OnProjectileCollision(pos, normal, collidingComponent, hitCollisionsGroups, actorIndex, shapeIndex);
		
		FindGameplayEntitiesInCylinder( entities, pos, 2, 4, 99, );
		
		for( i = 0; i < entities.Size(); i += 1 )
		{
			victim = entities[i];
		
			if ( victim && !collidedEntities.Contains(victim) && victim != thePlayer && spells_checkAttitude( (CActor)victim ) && victim.IsAlive())
			{
				damage = get_swords_damage_light();
				//theGame.witcherLog.AddMessage("damage " + damage );
				damage += damage * thePlayer.GetSpecialAttackTimeRatio();
				//theGame.witcherLog.AddMessage("damage calc " + damage );

				action = new W3DamageAction in this;
				action.Initialize( thePlayer, victim, this, thePlayer.GetName(), EHRT_Heavy, CPS_Undefined, false, false, true, false);
				action.SetProcessBuffsIfNoDamage(true);
				action.AddDamage( theGame.params.DAMAGE_NAME_SHOCK, sp_shock_dmg_mod() * damage );
				action.SetHitAnimationPlayType(EAHA_Default);
				
				if ( spells_can_dismember( (CActor)victim ) )
				{
					action.SetForceExplosionDismemberment();
				}
				
				theGame.damageMgr.ProcessAction( action );
				collidedEntities.PushBack(victim);
				delete action;
				
				victim.PlayEffect('yrden_shock');
			}
		}
	}
}

class W3MenschfeindAxii extends W3TraceGroundProjectile
{
	var action 				: W3DamageAction;
	var damage 				: float;
	var spellpower_final 	: float;
	var lastpos, pos		: Vector;
	var entities			: array<CGameplayEntity>;
	var i					: int;
	var effect_entity		: CEntity;

	event OnSpawned( spawnData : SEntitySpawnData )
	{	
		spellpower_final = get_spellpower_spells_signs();
	}
	
	event OnProjectileCollision( pos, normal : Vector, collidingComponent : CComponent, hitCollisionsGroups : array< name >, actorIndex : int, shapeIndex : int )
	{
		if ( !isActive || IsStopped() )
		{
			return true;
		}
		
		if(collidingComponent)
			victim = (CGameplayEntity)collidingComponent.GetEntity();
		else
			victim = NULL;
		
		super.OnProjectileCollision(pos, normal, collidingComponent, hitCollisionsGroups, actorIndex, shapeIndex);
		
		FindGameplayEntitiesInCylinder( entities, pos, 2, 4, 99, );
		
		for( i = 0; i < entities.Size(); i += 1 )
		{
			victim = entities[i];
		
			if ( victim && !collidedEntities.Contains(victim) && victim != thePlayer && spells_checkAttitude( (CActor)victim ) && victim.IsAlive())
			{
				damage = get_swords_damage_light();
				//theGame.witcherLog.AddMessage("damage " + damage );
				damage += damage * thePlayer.GetSpecialAttackTimeRatio();
				//theGame.witcherLog.AddMessage("damage calc " + damage );

				action = new W3DamageAction in this;
				action.Initialize( thePlayer, victim, this, thePlayer.GetName(), EHRT_Heavy, CPS_Undefined, false, false, true, false);
				action.SetProcessBuffsIfNoDamage(true);
				action.AddDamage( theGame.params.DAMAGE_NAME_FROST, sp_frost_dmg_mod() * damage );
				action.SetHitAnimationPlayType(EAHA_Default);
				
				if ( spells_can_dismember( (CActor)victim ) )
				{
					action.SetForceExplosionDismemberment();
				}
				
				if( RandF() <= 0.25 )
				{
					action.AddEffectInfo( EET_Frozen, 2.5 );
				}
				else
				{
					action.AddEffectInfo( EET_SlowdownFrost, 4 );
				}
				
				theGame.damageMgr.ProcessAction( action );
				collidedEntities.PushBack(victim);
				delete action;
				
				effect_entity = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.wintersouls_effects, true, ((CActor) victim) );
				effect_entity.PlayEffect( 'wintersouls_flame' );
				effect_entity.DestroyAfter(5);
			}
		}
	}
}

class W3MenschfeindQuen extends W3TraceGroundProjectile
{
	var action 				: W3DamageAction;
	var damage 				: float;
	var spellpower_final 	: float;
	var lastpos, pos		: Vector;
	var entities			: array<CGameplayEntity>;
	var i					: int;
	var effect_entity		: CEntity;

	event OnSpawned( spawnData : SEntitySpawnData )
	{	
		spellpower_final = get_spellpower_spells_signs();
	}
	
	event OnProjectileCollision( pos, normal : Vector, collidingComponent : CComponent, hitCollisionsGroups : array< name >, actorIndex : int, shapeIndex : int )
	{
		if ( !isActive || IsStopped() )
		{
			return true;
		}
		
		if(collidingComponent)
			victim = (CGameplayEntity)collidingComponent.GetEntity();
		else
			victim = NULL;
		
		super.OnProjectileCollision(pos, normal, collidingComponent, hitCollisionsGroups, actorIndex, shapeIndex);
		
		FindGameplayEntitiesInCylinder( entities, pos, 2, 4, 99, );
		
		for( i = 0; i < entities.Size(); i += 1 )
		{
			victim = entities[i];
		
			if ( victim && !collidedEntities.Contains(victim) && victim != thePlayer && spells_checkAttitude( (CActor)victim ) && victim.IsAlive())
			{
				damage = get_swords_damage_light();
				//theGame.witcherLog.AddMessage("damage " + damage );
				damage += damage * thePlayer.GetSpecialAttackTimeRatio();
				//theGame.witcherLog.AddMessage("damage calc " + damage );

				action = new W3DamageAction in this;
				action.Initialize( thePlayer, victim, this, thePlayer.GetName(), EHRT_Heavy, CPS_Undefined, false, false, true, false);
				action.SetProcessBuffsIfNoDamage(true);
				action.AddDamage( theGame.params.DAMAGE_NAME_POISON, sp_pois_dmg_mod() * damage );
				action.SetHitAnimationPlayType(EAHA_Default);
				
				if ( spells_can_dismember( (CActor)victim ) )
				{
					action.SetForceExplosionDismemberment();
				}
				
				if ( RandF() <=0.6 )
				{
					action.AddEffectInfo( EET_Poison, 4 );
					//theGame.witcherLog.AddMessage("DURATION " + MaxF( 3, MinF( 8, spellpower_final*3 ) ) );
				}
				
				theGame.damageMgr.ProcessAction( action );
				collidedEntities.PushBack(victim);
				delete action;
			}
		}
	}
}

class W3MenschfeindAard extends W3TraceGroundProjectile
{
	var action 				: W3DamageAction;
	var damage 				: float;
	var spellpower_final 	: float;
	var lastpos, pos		: Vector;
	var entities			: array<CGameplayEntity>;
	var i					: int;
	var effect_entity		: CEntity;

	event OnSpawned( spawnData : SEntitySpawnData )
	{	
		spellpower_final = get_spellpower_spells_signs();
	}
	
	event OnProjectileCollision( pos, normal : Vector, collidingComponent : CComponent, hitCollisionsGroups : array< name >, actorIndex : int, shapeIndex : int )
	{
		if ( !isActive || IsStopped() )
		{
			return true;
		}
		
		if(collidingComponent)
			victim = (CGameplayEntity)collidingComponent.GetEntity();
		else
			victim = NULL;
		
		super.OnProjectileCollision(pos, normal, collidingComponent, hitCollisionsGroups, actorIndex, shapeIndex);
		
		FindGameplayEntitiesInCylinder( entities, pos, 2, 4, 99, );
		
		for( i = 0; i < entities.Size(); i += 1 )
		{
			victim = entities[i];
		
			if ( victim && !collidedEntities.Contains(victim) && victim != thePlayer && spells_checkAttitude( (CActor)victim ) && victim.IsAlive())
			{
				damage = get_swords_damage_light();
				//theGame.witcherLog.AddMessage("damage " + damage );
				damage += damage * thePlayer.GetSpecialAttackTimeRatio();
				//theGame.witcherLog.AddMessage("damage calc " + damage );

				action = new W3DamageAction in this;
				action.Initialize( thePlayer, victim, this, thePlayer.GetName(), EHRT_Heavy, CPS_Undefined, false, false, true, false);
				action.SetProcessBuffsIfNoDamage(true);
				action.AddDamage( theGame.params.DAMAGE_NAME_FORCE, sp_force_dmg_mod() * damage );
				action.SetHitAnimationPlayType(EAHA_Default);
				
				if ( spells_can_dismember( (CActor)victim ) )
				{
					action.SetForceExplosionDismemberment();
				}
				
				if( RandF() <= 0.3){ action.AddEffectInfo( EET_Bleeding, 3 ); 			}
				if( RandF() <= 0.3)
				{	action.AddEffectInfo( EET_Knockdown, 3 );							}
				else
				{	action.AddEffectInfo( EET_LongStagger  );							}
				
				effect_entity = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.sword_ring_small_effects, true, ((CActor) victim) );
				effect_entity.PlayEffect( 'aard_cone_hit' );
				effect_entity.DestroyAfter(5);
				
				theGame.damageMgr.ProcessAction( action );
				collidedEntities.PushBack(victim);
				delete action;
			}
		}
	}
}

class W3MenschfeindIgni extends W3TraceGroundProjectile
{
	var action 				: W3DamageAction;
	var damage 				: float;
	var spellpower_final 	: float;
	var lastpos, pos		: Vector;
	var entities			: array<CGameplayEntity>;
	var i					: int;
	var effect_entity		: CEntity;

	event OnSpawned( spawnData : SEntitySpawnData )
	{	
		spellpower_final = get_spellpower_spells_signs();
	}
	
	event OnProjectileCollision( pos, normal : Vector, collidingComponent : CComponent, hitCollisionsGroups : array< name >, actorIndex : int, shapeIndex : int )
	{
		if ( !isActive || IsStopped() )
		{
			return true;
		}
		
		if(collidingComponent)
			victim = (CGameplayEntity)collidingComponent.GetEntity();
		else
			victim = NULL;
		
		super.OnProjectileCollision(pos, normal, collidingComponent, hitCollisionsGroups, actorIndex, shapeIndex);
		
		FindGameplayEntitiesInCylinder( entities, pos, 2, 4, 99, );
		
		for( i = 0; i < entities.Size(); i += 1 )
		{
			victim = entities[i];
		
			if ( victim && !collidedEntities.Contains(victim) && victim != thePlayer && spells_checkAttitude( (CActor)victim ) && victim.IsAlive())
			{
				damage = get_swords_damage_light();
				//theGame.witcherLog.AddMessage("damage " + damage );
				damage += damage * thePlayer.GetSpecialAttackTimeRatio();
				//theGame.witcherLog.AddMessage("damage calc " + damage );

				action = new W3DamageAction in this;
				action.Initialize( thePlayer, victim, this, thePlayer.GetName(), EHRT_Heavy, CPS_Undefined, false, false, true, false);
				action.SetProcessBuffsIfNoDamage(true);
				action.AddDamage( theGame.params.DAMAGE_NAME_FIRE, sp_fire_dmg_mod() * damage  );
				action.SetHitAnimationPlayType(EAHA_Default);
				
				action.SetHitEffect('igni_cone_hit', false, false);
				action.SetHitEffect('igni_cone_hit', true, false);
				action.SetHitReactionType(EHRT_Igni, false);
				
				if ( spells_can_dismember( (CActor)victim ) )
				{
					action.SetForceExplosionDismemberment();
				}
				
				if( RandF() <= 0.2 )
				{
					action.AddEffectInfo( EET_Burning, 1.5 );
				}
				
				effect_entity = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.fire_gnosis_effects, true, ((CActor) victim) );
				effect_entity.PlayEffect( 'flame' );
				effect_entity.DestroyAfter(5);
				
				theGame.damageMgr.ProcessAction( action );
				collidedEntities.PushBack(victim);
				delete action;
			}
		}
	}
}

function deal_damage_bolt_yrden( pos : Vector )
{
	var entities		: array<CGameplayEntity>;
	var victimtarget	: CActor;
	var action 			: W3DamageAction;
	var damage			: float;
	var effect 			: CEntity;
	var i 				: int;
	
	FindGameplayEntitiesInSphere( entities, pos, 3.5, 100 );
	for( i = 0; i < entities.Size(); i += 1 )
	{
		victimtarget = (CActor)entities[i];
		if ( victimtarget && victimtarget != thePlayer && spells_checkAttitude( victimtarget ) && victimtarget.IsAlive() ) 
		{
			damage = get_damage_value_for_projectile( victimtarget, get_spellpower_spells( false, S_Magic_3 ) );
			damage *= get_xbow_spells_dmg_mod();
			damage += damage * get_overall_mult();
			
			action = new W3DamageAction in theGame.damageMgr;
			action.Initialize(thePlayer,victimtarget,NULL,thePlayer.GetName(),EHRT_Heavy,CPS_Undefined,false, false, true, false );
			action.SetProcessBuffsIfNoDamage(true);
			action.SetCanPlayHitParticle(false);
		
			action.AddDamage( theGame.params.DAMAGE_NAME_SHOCK, sp_shock_dmg_mod() * damage );
			
			if ( spells_can_dismember( victimtarget ) )
			{
				action.SetForceExplosionDismemberment();
			}
			
			theGame.damageMgr.ProcessAction( action );
			delete action;
			
			effect = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().CommonSpells.great_swamp_effects, true, victimtarget );
			effect.PlayEffect( 'yrden_shock_cut' );			
			effect.DestroyAfter(5);
		}
	}
}

function deal_damage_bolt_axii( pos : Vector )
{
	var entities		: array<CGameplayEntity>;
	var victimtarget	: CActor;
	var action 			: W3DamageAction;
	var damage			: float;
	var effect 			: CEntity;
	var sloweffect 		: SCustomEffectParams;
	var i 				: int;
	
	GetMagicVigil().set_magic_spellpower( get_spellpower_spells( false, S_Magic_5 ) );
	
	FindGameplayEntitiesInSphere( entities, pos, 5, 100 );
	for( i = 0; i < entities.Size(); i += 1 )
	{
		if ( !entities[i].HasTag('spells_custom_projs') )
		{
			entities[i].OnAardHit( NULL );
		}
	
		victimtarget = (CActor)entities[i];
		if ( victimtarget && victimtarget != thePlayer && spells_checkAttitude( victimtarget ) && victimtarget.IsAlive() ) 
		{
			sloweffect.effectType = EET_SpellsSlowDownAverage;
			sloweffect.creator = thePlayer;
			sloweffect.duration = 5;
			victimtarget.AddEffectCustom(sloweffect);
		}
	}
}



class W3ThrownDaggerSpell extends W3AdvancedProjectile
{
	var boneName 					: name;
	var actorVictim					: CActor;
	var dmg_action                  : W3DamageAction;
	var victimsand					: CNewNPC;	
	var entities 					: array< CGameplayEntity >;
	var i	 						: int;
	var lastCollisionFxPos 			: Vector;
	var spellpower 					: SAbilityAttributeValue;
	var damage						: Float;
	var ent 						: CEntity;
	var victims						: array<CGameplayEntity>;
	var spellpower_final			: float;
	var comp						: CMeshComponent;
	var rot 						: EulerAngles;
	var rotg 						: EulerAngles;
	var x,y,z			            : float;
	var stopped						: bool;
	var res 						: bool;
	var position_0					: Vector;

	event OnSpawned( spawnData : SEntitySpawnData )
	{
		x = 1.5;
		y = 1;
		z = 1.5;
		stopped = false;
		
		AddTimer('check_attachment', 0.1, true );
	}
	
	timer function check_attachment( dt : float , id : int)
	{
		if ( stopped && !res )
		{
			//theGame.witcherLog.AddMessage("NOT ATTACHED !!!!!!!" );
			safe_destroy();
		}
	}
	
	timer function safelock_destroy( dt : float , id : int)
	{
		safe_destroy();
	}
	
	function safe_destroy()
	{
		position_0 = GetWorldPosition();
		position_0.Z -= 10;
		this.Teleport( position_0 );
		res = true;
		DestroyAfter(1);
	}
	
	event OnProjectileInit()
	{
		if ( HasTag('spells_from_sign') )
		{
			spellpower_final = GetMagicVigil().get_magic_spellpower();
			//theGame.witcherLog.AddMessage("SPELL POWER = " + (string)spellpower_final + "HAS TAG" + (string)HasTag('spells_from_sign') );
		}
		else
		{
			spellpower_final = get_spellpower_spells( true );
			//theGame.witcherLog.AddMessage("SPELL POWER = " + (string)spellpower_final );
		}
		
		GetMagicVigil().set_magic_spellpower( spellpower_final );
		
		comp = (CMeshComponent)this.GetComponentByClassName('CMeshComponent');
		//comp.SetScale( Vector( x, y, z ) );
		comp.SetVisible( false );
		
		AddTimer('set_visible_spell_dagger', 0.4 );
	}
	timer function set_visible_spell_dagger( dt : float , id : int)
	{
		comp.SetVisible( true );
		rot = comp.GetLocalRotation();
		rot.Pitch -= 90;
		comp.SetRotation( rot );
		//PlayEffect('appear');
		PlayEffect('glow');
		//PlayEffect('trail2');
		//PlayEffect('trail3');
		
	}
	
	function destroy_proj()
	{
		StopAllEffectsAfter(3);
		DestroyAfter(5);
	}
	timer function thaw( dt : float , id : int)
	{
		x -= 0.05;
		y -= 0.025;
		z -= 0.05;
		if ( x <= 0 || y <= 0 )
		{ Destroy(); }
		comp.SetScale( Vector( x, y, z ) );
	}
	
	event OnDestroyed()
	{
	}
	
	event OnProjectileCollision( pos, normal : Vector, collidingComponent : CComponent, hitCollisionsGroups : array< name >, actorIndex : int, shapeIndex : int )
	{
		var meshComponent		: CMeshComponent;
		var arrowHitPos			: Vector;
		var arrowSize			: Vector;
		var boundingBox			: Box;
		var rotMat				: Matrix;
		var boneRotation : EulerAngles;
		var bonePosition : Vector;
	
		
		if(collidingComponent)
			victim = (CGameplayEntity)collidingComponent.GetEntity();
		
		if( collidingComponent && !hitCollisionsGroups.Contains( 'Static' ) )
		{	
			actorVictim = (CActor)victim;
			
			if ( hitCollisionsGroups.Contains( 'Ragdoll' ) && actorVictim )
			{
				if ( check_for_disarming2_spells( actorIndex, actorVictim) )
				{
					actorVictim.DropItemFromSlot( 'r_weapon', true );
				}
			}
			
			if ( victim && !collidedEntities.Contains(victim) && victim != thePlayer && spells_checkAttitude( actorVictim ) && victim.IsAlive())
			{
				StopProjectile();
				stopped = true;
				destroy_proj();
				DealDamageToVictimProj( victim );
			
				
				collidedEntities.PushBack(victim);
				
				if ( hitCollisionsGroups.Contains( 'Ragdoll' ) )
				{
					
				
					arrowHitPos = pos;
					meshComponent = (CMeshComponent)GetComponentByClassName('CMeshComponent');
					if( meshComponent )
					{
						boundingBox = meshComponent.GetBoundingBox();
						arrowSize = boundingBox.Max - boundingBox.Min;
						
						rotMat = MatrixBuiltRotation( this.GetWorldRotation() );
						rotMat = MatrixGetInverted( rotMat );
						arrowSize = VecTransformDir( rotMat, arrowSize );
						
						//if( arrowSize.Y > 0 )	
						//	arrowHitPos += RotForward(  this.GetWorldRotation() ) * arrowSize.Y * 0.1f; 
						//else	
						//	arrowHitPos -= RotForward(  this.GetWorldRotation() ) * arrowSize.Y * 0.9f; 
					}
				
					boneName = ((CMovingPhysicalAgentComponent)actorVictim.GetMovingAgentComponent()).GetRagdollBoneName(actorIndex);
					
					
					if ( boneName )
					{
						//actorVictim.GetBoneWorldPositionAndRotationByIndex( actorVictim.GetBoneIndex( boneName ), bonePosition, boneRotation );
						res = this.CreateAttachmentAtBoneWS(actorVictim, boneName, arrowHitPos, this.GetWorldRotation());
					}
					else
					{
						res = this.CreateAttachmentAtBoneWS(actorVictim, 'torso3', arrowHitPos, this.GetWorldRotation());
					}
					
					if ( !res ) 
					{  
						DestroyAllEffects();
						comp.SetVisible( false );
					}
				}
			}
		}
		else
		if ( ( hitCollisionsGroups.Contains( 'Terrain' ) || hitCollisionsGroups.Contains( 'Static' ) || hitCollisionsGroups.Contains( 'Foliage' ) ) && !stopped )
		{
			StopProjectile();
			destroy_proj();
			
			this.SoundEvent("cmb_arrow_impact_dirt");
			
			arrowHitPos = pos;
			meshComponent = (CMeshComponent)GetComponentByClassName('CMeshComponent');
			if( meshComponent )
			{
				boundingBox = meshComponent.GetBoundingBox();
				arrowSize = boundingBox.Max - boundingBox.Min;
				//arrowHitPos -= RotForward(  this.GetWorldRotation() ) * arrowSize.X * 0.7f; 
			}
			Teleport( arrowHitPos );
			
			res = true;
		}	
		else 
		{
			return false;
		}
		
		FactsAdd("Stealth_shouldReactToArdatArrow",, 1 );
	}
	
	function DealDamageToVictimProj( victim : CGameplayEntity )
	{
		var action 								: W3DamageAction;
		var victimtarget						: CActor;
		
		victimtarget = (CActor)victim;
		if ( victimtarget && victimtarget != thePlayer && spells_checkAttitude( victimtarget ) && victimtarget.IsAlive() ) 
		{
			damage = get_damage_value_for_projectile( victimtarget, spellpower_final );
			damage *= 0.25;
			
			action = new W3DamageAction in theGame.damageMgr;
			action.Initialize(thePlayer,victimtarget,this,thePlayer.GetName(),EHRT_Heavy,CPS_Undefined,false, false, true, false );
			action.SetProcessBuffsIfNoDamage(true);
			action.SetCanPlayHitParticle( true );
			action.SetHitAnimationPlayType(EAHA_Default);
		
			action.AddDamage(theGame.params.DAMAGE_NAME_ELEMENTAL, sp_elem_dmg_mod() * damage );
			//action.AddDamage(theGame.params.DAMAGE_NAME_DIRECT, sp_direct_dmg_mod() * damage * 0.5 );
		
			//action.AddEffectInfo( EET_Stagger );
			
			if ( RandF() <=0.5 )
			{
				action.AddEffectInfo( EET_Poison, 7 );
			}
			else
			{
				action.AddEffectInfo( EET_Bleeding, 7 );
			}
			
			//theGame.witcherLog.AddMessage("DURATION " + MaxF( 3, MinF( 8, spellpower_final*3 ) ) );
			
			this.SoundEvent( "cmb_arrow_impact_body" );
			
			theGame.damageMgr.ProcessAction( action );
			delete action;
			
			collidedEntities.PushBack(victim);
		}
	}
}

class UlacileThreadFakeProjectile extends W3AdvancedProjectile
{
	var meshComp 				: CMeshComponent;
	var alphaValue 				: float;
	var ulacileDestination		: Vector;
	
	event OnSpawned( spawnData : SEntitySpawnData )
	{
		meshComp = (CMeshComponent)GetComponentByClassName( 'CMeshComponent' );
		if( meshComp )
		{
			//meshComp.SetVisible( false );
		}
		
		AddTimer('failSafeCancel', 10 );
	}

	event OnProjectileCollision( pos, normal : Vector, collidingComponent : CComponent, hitCollisionsGroups : array< name >, actorIndex : int, shapeIndex : int )
	{
		if( hitCollisionsGroups.Contains( 'Static' ) || hitCollisionsGroups.Contains( 'Dynamic' ) || hitCollisionsGroups.Contains( 'Terrain' ) )
		{
			//ulacileDestination = pos;
			//ulacileThreadTransfer();
			theGame.GetGuiManager().ShowNotification( "ProjectileCollision ", 5000 );
			GetMagicVigil().ulacileThreadTransfer( pos, NULL );
		}
	}
	
	function ulacileThreadTransfer()
	{
		var aSett 		: SAnimatedComponentSlotAnimationSettings;
	
		thePlayer.BlockAllActions( 'ulacileThreadTransfer', true );
	
		if ( GetMagicVigil().is_in_manual_aiming )
		{
			GetMagicVigil().clean_manual_aiming();
		}
		//thePlayer.RaiseForceEvent( 'ForceIdle' );
		aSett.blendIn = 0.05f;
		aSett.blendOut = 0.5f;
		//thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_geralt_sword_dodge_pirouette_rp_f_01_spells', 'PLAYER_SLOT', aSett );
		
		AddTimer('ulacileThreadTransferTimer', 			0.0001 / thePlayer.GetAnimationTimeMultiplier(), true 	);
		AddTimer('ulacileThreadTransferTimerCancel', 	1 / thePlayer.GetAnimationTimeMultiplier() 		);
	}
	timer function ulacileThreadTransferTimer( deltaTime : float , id : int)
	{
		if( VecDistance2D( thePlayer.GetWorldPosition(), ulacileDestination ) > 0.1 || alphaValue >= 0.99 )
		{
			thePlayer.Teleport( LerpV( thePlayer.GetWorldPosition(), ulacileDestination, alphaValue ) );
			alphaValue += 0.01;
		}
		else
		{
			ulacileThreadTransferCancel();
		}
	}	
	timer function ulacileThreadTransferTimerCancel( time : float, id : int)
	{
		ulacileThreadTransferCancel();
	}
	function ulacileThreadTransferCancel()
	{
		thePlayer.BlockAllActions( 'ulacileThreadTransfer', false );
		RemoveTimer( 'ulacileThreadTransferTimer' 		);
		RemoveTimer( 'ulacileThreadTransferTimerCancel' );
		
		Destroy();
	}
	
	timer function failSafeCancel( deltaTime : float , id : int)
	{
		toDestroy();
	}
	
	function toDestroy()
	{
		ulacileThreadTransferCancel();
	
	
		Destroy();
	}
	
}


statemachine class Gnosis_Firefly extends CProjectileTrajectory
{
	var i 							: int;
	var damage 						: Float; 
	var victims						: array<CGameplayEntity>;
	var checkedTargets				: array<CActor>;
	var spellpower_final			: float;
	var comp						: CMeshComponent;
	var range						: float;
	
	var actor						: CActor;
	var flyTo						: Vector;
	
	var bouncing					: bool;
	var bounceTime					: float;
	var internalBouncing			: bool;
	var shootedAt					: bool;
	
	var sound						: CEntity;
	
	var active						: bool;
	var victimHit					: CActor;
	
	var prSpeed						: float;
	var prSpeedO					: float;
	var mainEffect, hitEffect, dmg	: name;
	var pScaleX, pScaleY, pScaleZ	: float;	
	
	var breakFlight					: bool;
	var projsTmp					: array<Gnosis_Firefly>;
	var leader						: bool;
	var forceWait					: bool;
	var forceWaitTime				: float;
	var rot							: EulerAngles;
	var iScaleX, iScaleY, iScaleZ	: float;
	
	function SetTarget( ffMainEff, ffHitEff, ffDmg : name, fly : Vector )
	{
		mainEffect	= ffMainEff;
		hitEffect	= ffHitEff;
		dmg			= ffDmg;
		
		if ( dmg == theGame.params.DAMAGE_NAME_FIRE || dmg == theGame.params.DAMAGE_NAME_FROST )
		{
			sound.SoundEvent("magic_sorceress_vfx_fireball_fire_fx_loop_start");
		}
		else
		if ( dmg == theGame.params.DAMAGE_NAME_SHOCK )
		{
			sound.SoundEvent("sign_yrden_cast_loop");
			SoundEvent("sign_yrden_ready");
		}
		else
		if ( dmg == theGame.params.DAMAGE_NAME_POISON )
		{
			sound.SoundEvent("monster_pixies_combat_smoke_LP");
			SoundEvent("monster_pixies_combat_appear");
		}
		else
		if ( dmg == theGame.params.DAMAGE_NAME_ELEMENTAL )
		{
			sound.SoundEvent("qu_km_403_meteorite_smoke_and_fire_loop");
			SoundEvent("cmb_fistfight_swoosh_04");
		}
		
		PlayEffect( mainEffect );
		
		flyTo = fly;
		
		GotoState('Firefly_directionProcess');
		
		AddTimer('checkTarget', 1.5, true );
	}
	
	event OnSpawned( spawnData : SEntitySpawnData )
	{
		GetMagicVigil().incrementFireFlies( true );
	
		comp = (CMeshComponent)this.GetComponentByClassName('CMeshComponent');
		comp.SetScale( Vector ( 0.f, 0.f, 0.f ) );
		rot = comp.GetLocalRotation();
		rot.Pitch -= 90;
		comp.SetRotation( rot );
		
		
		AddTimer('stopFirefly', 20 );
		
		bounceTime = 0.5;
		
		sound = theGame.CreateEntity( getQSSpawner().CommonSpells.dummy_light_ent, GetWorldPosition() );
		sound.CreateAttachment( this );
		
		active = true;
		victimHit = NULL;
		
		pScaleX = 0.2;
		pScaleY = 0.2;
		pScaleZ = 2.6;
		
		iScaleX = 0.3;
		iScaleY = 0.3;
		iScaleZ = 1.5;
		
		forceWaitTime = 3;
	}
	
	timer function stopFirefly( deltaTime : float , id : int)
	{
		//StopProjectile();
		active = false;
	}
	
	timer function checkTarget( deltaTime : float , id : int)
	{
		if ( !actor || !actor.IsAlive() )
		{
			checkedTargets.Clear();
			checkedTargets = thePlayer.GetMoveTargets();
			if ( checkedTargets.Size() > 0 )
			{
				for( i=checkedTargets.Size()-1; i>=0; i-=1)
				{	
					if ( !spells_checkAttitude( checkedTargets[i] ) || ((CMovingPhysicalAgentComponent)checkedTargets[i].GetMovingAgentComponent()).GetSubmergeDepth() <= -1 )
					{
						checkedTargets.EraseFast( i );
					}
				}
			
				actor = checkedTargets[ RandRange( checkedTargets.Size() ) ];
			}
		}
	}
	
	event OnProjectileInit()
	{
		if ( HasTag('spells_from_sign') )
		{
			spellpower_final = GetMagicVigil().get_magic_spellpower();
			//theGame.witcherLog.AddMessage("SPELL POWER = " + (string)spellpower_final + "HAS TAG" + (string)HasTag('spells_from_sign') );
		}
		else
		{
			spellpower_final = get_spellpower_spells( true );
			//theGame.witcherLog.AddMessage("SPELL POWER = " + (string)spellpower_final );
		}
		
		range = 1.5;
	}
	
	event OnProjectileCollision( pos, normal : Vector, collidingComponent : CComponent, hitCollisionsGroups : array< name >, actorIndex : int, shapeIndex : int )
	{
		if ( breakFlight )
		{
			return true;
		}
		if ( IsStopped() )
		{
			return true;
		}
		if ( !active )
		{
			return true;
		}
		
		
		if(collidingComponent)
			victim = (CGameplayEntity)collidingComponent.GetEntity();
		else
			victim = NULL;
		
		if ( victim && !spells_checkAttitude( (CActor)victim ) && !bouncing )
		{
			bouncing 	= true;
			shootedAt 	= false;
			AddTimer('bouncingOff', bounceTime );
		}
		
		if ( victim && !((CActor)victim) )
		{
			if ( dmg == theGame.params.DAMAGE_NAME_FIRE )
			{
				victim.OnIgniHit( NULL );
			}
			else
			if ( dmg == theGame.params.DAMAGE_NAME_FROST )
			{
				victim.OnFrostHit( NULL );
			}
		}
		
		if ( victim && !victims.Contains(victim) && spells_checkAttitude( (CActor)victim ) )
		{
			DealDamageProj( victim, hitCollisionsGroups.Contains( 'Ragdoll' ), actorIndex, pos );
		}
		else if ( hitCollisionsGroups.Contains( 'Terrain' ) || hitCollisionsGroups.Contains( 'Static' ) || hitCollisionsGroups.Contains( 'Water' ) || hitCollisionsGroups.Contains( 'Foliage' ) )
		{
			if ( !internalBouncing )
			{
				bouncing 	= true;
				internalBouncing = true;
				shootedAt 	= false;
				AddTimer('bouncingOff', 		bounceTime );
				AddTimer('internalBouncingOff', 0.1 );
				//theGame.witcherLog.AddMessage( "collision" );
				
				if ( !leader )
				{
					ShootProjectileAtPosition( 0, prSpeed*0.4, pos + normal + VecRand2D() );
				}
				else
				{
					OnContinueFlightLeader( true, prSpeed*0.4, pos + normal + VecRand2D() );
				}
			}
		}
		
		FactsAdd("Stealth_shouldReactToSpellsProjectile",, 1 );
	}
	
	function DealDamageProj( victim : CGameplayEntity, optional attach : bool, optional actorIndex : int, optional pos : Vector )
	{
		var ent 				: CEntity;
		var damageAreaEntity 	: CDamageAreaEntity;
		var entities	 		: array<CGameplayEntity>;
		var i					: int;
		var surface				: CGameplayFXSurfacePost;
		
		DealDamageToVictimProj( victim );
		
		//StopProjectile();
		active = false;
		victimHit = (CActor)victim;
		
		if ( !leader )
		{
			StopAllEffects();
		}
		
		if ( hitEffect != 'explosion_ulacile' && hitEffect != 'explosion_ice' )
		{
			PlayEffect( hitEffect );
		}
		
		if ( hitEffect == 'shouldAttach' )
		{
			StopProjectile();
			if ( attach && victim.IsAlive() )
			{
				attachProj( victim, actorIndex, pos );
			}
		}
		
		if ( hitEffect == 'explosion_ice' )
		{
			if ( leader )
			{
				StopEffect('ice_trail');
				StopProjectile();
			
				for( i = 0; i < projsTmp.Size(); i += 1 )
				{
					projsTmp[i].Destroy();
				}
				projsTmp.Clear();
				
				if ( attach && victim.IsAlive() )
				{
					attachProj( victim, actorIndex, pos );
				}
				else
				{
					PlayEffect( 'explosion_ice_add' );
				
					StopAllEffects();
					comp.SetScale( Vector ( 0, 0, 0 ) );
					DestroyEffect('frozen');
					PlayEffect( 'explosion_ice_real' );
					DestroyAfter( 5 );
				}
			}
			else
			{
				PlayEffect( hitEffect );
			}
		
		}
		
		
		RemoveTag('spells_fireflies_to_converge');
		
		DestroyAfter(10);
	}
	
	function DealDamageToVictimProj( victim : CGameplayEntity )
	{
		var action 								: W3DamageAction;
		var victimtarget						: CActor;
		
		sound.Destroy();
		
		victimtarget = (CActor)victim;
			
		damage = get_damage_value_for_projectile( victimtarget, spellpower_final );
		damage /= 20;
		
		action = new W3DamageAction in theGame.damageMgr;
		action.Initialize(thePlayer,victimtarget,this,thePlayer.GetName(),EHRT_Heavy,CPS_Undefined,false, false, true, false );
		action.SetProcessBuffsIfNoDamage(true);
		action.SetCanPlayHitParticle(false);
		action.SetSuppressHitSounds(true);
		
		if ( dmg == theGame.params.DAMAGE_NAME_FIRE )
		{
			action.AddDamage( theGame.params.DAMAGE_NAME_FIRE, sp_fire_dmg_mod() * damage );
			if ( RandF() <=0.05 )
			{
				action.AddEffectInfo( EET_Burning, 1 );
			}
			if ( spells_can_dismember( victimtarget ) )
			{
				action.SetForceExplosionDismemberment();
			}
			victimtarget.SoundEvent('fx_fire_geralt_fire_hit');
			victim.OnIgniHit( NULL );
		}
		else
		if ( dmg == theGame.params.DAMAGE_NAME_FROST )
		{
			action.AddDamage( theGame.params.DAMAGE_NAME_FROST, sp_frost_dmg_mod() * damage );
			if ( RandF() <=0.05 )
			{
				action.AddEffectInfo( EET_SlowdownFrost, 2 );
			}
			if ( spells_can_dismember( victimtarget ) )
			{
				action.SetForceExplosionDismemberment();
			}
			victimtarget.SoundEvent('fx_fire_geralt_fire_hit');
			victim.OnFrostHit( NULL );
		}
		else
		if ( dmg == theGame.params.DAMAGE_NAME_SHOCK )
		{
			action.AddDamage( theGame.params.DAMAGE_NAME_SHOCK, sp_shock_dmg_mod() * damage );
			/*if ( RandF() <=0.05 )
			{
				action.AddEffectInfo( EET_SlowdownFrost, 2 );
			}*/
			if ( spells_can_dismember( victimtarget ) )
			{
				action.SetForceExplosionDismemberment();
			}
			victimtarget.SoundEvent('amb_dyn_bob_electric_cage_fx_lightning_hit');
		}
		else
		if ( dmg == theGame.params.DAMAGE_NAME_POISON )
		{
			action.AddDamage( theGame.params.DAMAGE_NAME_POISON, sp_pois_dmg_mod() * damage );
			if ( RandF() <=0.05 )
			{
				action.AddEffectInfo( EET_Poison, 2 );
			}
			victimtarget.SoundEvent('cmb_arrow_impact_body');
		}
		else
		if ( dmg == theGame.params.DAMAGE_NAME_ELEMENTAL )
		{
			if ( RandF() <=0.05 )
			{
				action.AddEffectInfo( EET_SlowdownFrost, 3 );
			}
			if ( leader )
			{
				damage *= 6;
			}
			else
			{
				victimtarget.SoundEvent('fx_fire_geralt_fire_hit');
			}
			
			action.AddDamage(theGame.params.DAMAGE_NAME_ELEMENTAL, sp_elem_dmg_mod() * damage * 0.5 );
			action.AddDamage(theGame.params.DAMAGE_NAME_FROST, sp_frost_dmg_mod() * damage * 0.5 );
			
			if ( spells_can_dismember( victimtarget ) )
			{
				action.SetForceExplosionDismemberment();
			}
		}
		
		
		if ( ((CNewNPC) victimtarget).IsInHitAnim() )
		{
			action.SetHitReactionType( EHRT_None );
		}
		
		theGame.damageMgr.ProcessAction( action );
		action.SetSuppressHitSounds(false);
		delete action;

		victims.PushBack(victim);
	}
	function attachProj( victim : CGameplayEntity, actorIndex : int, pos : Vector )
	{
		var actVic			: CActor;
		var boneName		: name;
		var	res				: bool;
		var x,y,z			: float;
		var arrowSize		: Vector;
		var boundingBox		: Box;
		
		res = false;
		
		actVic = (CActor)victim;
		
		boneName = ((CMovingPhysicalAgentComponent)actVic.GetMovingAgentComponent()).GetRagdollBoneName(actorIndex);
		
		if( IsNameValid(boneName) )
		{
			
			if ( hitEffect == 'shouldAttach' )
			{
				pos += RotForward(  this.GetWorldRotation() ) * 1 * -0.3; //poison
			}
			else
			if ( hitEffect == 'explosion_ice' )
			{
				pos += RotForward(  this.GetWorldRotation() ) * 1 * -0.2; 
			}
				
			if ( boneName )
			{
				res = this.CreateAttachmentAtBoneWS(actVic, boneName, pos, this.GetWorldRotation());
			}
			else
			{
				res = this.CreateAttachmentAtBoneWS(actVic, 'torso3', pos, this.GetWorldRotation());
			}
		
			if ( res )	// werk
			{
				if ( hitEffect == 'shouldAttach' )
				{
					comp.SetScale( Vector ( pScaleX, pScaleY, pScaleZ ) );
					PlayEffect('poison_hit');
				}
				else
				if ( hitEffect == 'explosion_ice' )
				{
					actVic.SoundEvent('cmb_arrow_impact_body');
				
					PlayEffect( 'explosion_ice_add' );
					StopEffect( mainEffect );
					DestroyAfter( 10 );
					AddTimer('keepFrozenEffect', 0.5, true );
					AddTimer('preDestroyFrozen', 9 );
				}
			}
			else
			{
				if ( hitEffect == 'explosion_ice' )
				{
					actVic.SoundEvent('monster_golem_dao_dialog_mv_fs_dirt');
					
					PlayEffect( 'explosion_ice_add' );
				
					StopAllEffects();
					comp.SetScale( Vector ( 0, 0, 0 ) );
					DestroyEffect('frozen');
					PlayEffect( 'explosion_ice_real' );
					DestroyAfter( 5 );
				}
			}
		}
	}
	
	timer function keepFrozenEffect( deltaTime : float , id : int)
	{
		PlayEffect('frozen');
	}
	
	timer function preDestroyFrozen( deltaTime : float , id : int)
	{
		RemoveTimer('keepFrozenEffect');
		DestroyEffect('frozen');
		comp.SetScale( Vector ( 0, 0, 0 ) );
	}
	
	timer function bouncingOff( deltaTime : float , id : int)
	{
		bouncing 			= false;
	}
	timer function internalBouncingOff( deltaTime : float , id : int)
	{
		internalBouncing 	= false;
	}
	timer function forceWaitEnd( deltaTime : float , id : int)
	{
		forceWait 	= false;
	}
	
	event OnAardHit( sign : W3AardProjectile )
	{
		if ( IsStopped() || !active || breakFlight || leader )
		{
			return false;
		}
		
		bouncing 	= true;
		shootedAt 	= false;
		AddTimer('bouncingOff', bounceTime );
		
		this.bounceOfVelocityPreserve = 0.7;
		this.BounceOff( VecRand2D(), this.GetWorldPosition() );
	}
	
	event OnStopAndConverge( val : bool, optional fParent : Gnosis_Firefly, optional speed : float, optional bPos : Vector ){}
	event OnContinueFlightLeader( optional shoot : bool, optional speed : float, optional bPos : Vector ){}
	
	
	event OnRangeReached()
	{
		if ( hitEffect == 'explosion_ice' )
		{
			if ( leader )
			{
				OnContinueFlightLeader();
			}
		}
	}
	
	event OnDestroyed()
	{
		sound.Destroy();
	}
}

state Firefly_directionProcess in Gnosis_Firefly
{
	var	normalOscillationSpeed			: float;
	var currentOscillation				: float;
	var normalToTarget					: Vector;
	var direction						: float;
	var normalOscillation				: float;
	var normalOscillationRange			: SRangeF;
	
	var verticalOscillationRange		: SRangeF;
	var currentVerticalOscillation		: float;
	var VerticalOscillation				: float;
	var verticalOscillationSpeed		: float;

	var vecTo							: Vector;
	var currentPos						: Vector;
	var previousPos						: Vector;
	var targetPos						: Vector;
	var pos								: Vector;
	var someAcc							: float;
	var addAcc							: float;
	var prAngle							: float;
	var prAngleDecrease					: float;
	
	var distTo							: float;
	
	var currentTime, timestamp			: float;
	
	var targetPosition					: Vector;
	var	targetPositionPost				: Vector;
	
	var initialLaunch					: bool;
	var sleepBeforeConverge				: float;

	event OnEnterState( prevStateName : name )
	{
		sleepBeforeConverge = 1;
	
		if ( parent.hitEffect != 'explosion_ulacile' )
		{
			verticalOscillationRange.min 	= -7;
			verticalOscillationRange.max 	= 7;
		}
		else
		{
			verticalOscillationRange.min 	= -10;
			verticalOscillationRange.max 	= 10;
		}
		verticalOscillationSpeed		= 30;
	
		
		normalOscillationRange.min 		= -10;
		normalOscillationRange.max 		= 10;
		normalOscillationSpeed			= 20;
		parent.prSpeed					= 10; if ( parent.hitEffect == 'explosion_ice' ) { parent.prSpeed = 5; }
		parent.prSpeedO					= parent.prSpeed;
		someAcc							= 50; /*if ( parent.hitEffect == 'explosion_ice' ) { someAcc = 25; }*/
		prAngle 						= 60;
		prAngleDecrease					= prAngle * 0.1;
		initialLaunch = true;
		
		if ( parent.hitEffect != 'explosion_ulacile' )
		{
			normalOscillationSpeed 			= RandRange( (int)(normalOscillationSpeed * 1.5 ), (int)(normalOscillationSpeed * 0.1) );
			verticalOscillationSpeed 		= RandRange( (int)(verticalOscillationSpeed * 1.5 ), (int)(verticalOscillationSpeed * 0.1));
		}
		// 176
		
		if ( RandF() > 0.5f)
		{
			normalOscillation = normalOscillationRange.max;
		}
		else 
		{
			normalOscillation = normalOscillationRange.min;
		}
		
		if( RandF() > 0.5f)	
		{
			VerticalOscillation = verticalOscillationRange.max;
		}
		else 
		{
			VerticalOscillation = verticalOscillationRange.min;
		}
		
		flying();
	}

	entry function flying()
	{
		currentTime = theGame.GetEngineTimeAsSeconds();
		timestamp = currentTime + 0.3;
	
	
		while( true )
		{
			if ( parent.IsStopped() )
			{
				cancelFly();
			}
			if ( !parent.active )
			{
				cancelFly();
			}
			
			currentTime = theGame.GetEngineTimeAsSeconds();
			
			if ( !parent.bouncing && !parent.shootedAt )
			{
				if ( initialLaunch )
				{
					if ( currentTime < timestamp )
					{
						
					}
					else 
					if ( prAngle > 5 )
					{
						prAngle -= prAngleDecrease;
					}
					else
					{
						prAngle = 0;
					}
					
					if ( prAngle == 0 && currentTime >= ( timestamp + 0.7 ) )
					{
						initialLaunch = false;
					}
				}
				
				currentPos 	= parent.GetWorldPosition();
				previousPos = currentPos;
			
				if ( parent.actor )
				{
					targetPos 		= parent.actor.GetWorldPosition();
					vecTo 			= targetPos - currentPos;
				}
				else
				{
					targetPos 		= parent.flyTo;
					vecTo 			= parent.flyTo - currentPos;
				}
				
				distTo = VecDistanceSquared( currentPos, targetPos );
				
				if ( distTo > 4*4 || !parent.actor || !parent.actor.IsAlive() || initialLaunch || parent.forceWait )
				{
					if ( !initialLaunch )
					{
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
					}
					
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
					normalToTarget 	= VecCross( vecTo, Vector( 0,0,1 ) );
					normalToTarget	= VecNormalize( normalToTarget );
					direction		= currentOscillation;

					currentPos 		= currentPos + normalToTarget *  direction;
					currentPos.Z 	= currentPos.Z + currentVerticalOscillation;
				}
				
				if ( initialLaunch )
				{
					parent.prSpeed = parent.prSpeedO * 0.4;
				}
				else
				{
					parent.prSpeed = parent.prSpeedO;
				}
				
				if ( distTo > 10*10 )
				{
					addAcc = someAcc * 1.5;
				}
				else
				{
					addAcc = someAcc * 0.5;
				}
			
				pos = currentPos + VecNormalize( targetPos - currentPos  ) * ( someAcc + addAcc ) * theTimer.timeDelta;
				
				//theGame.witcherLog.AddMessage("DIST = " + VecDistance( previousPos, previousPos + ( pos - previousPos )*0.1 ) );
				//pos = Spells_TraceFloor_Obstacles( previousPos, previousPos + ( pos - previousPos ) );
				
				if ( distTo < 4*4 && parent.actor && parent.actor.IsAlive() && !initialLaunch && !parent.forceWait )
				{
					if ( parent.hitEffect == 'explosion_ice' )
					{
						checkQuantity();
					}
					
					parent.shootedAt = true;
					
					targetPosition 		= parent.actor.GetWorldPosition();
					targetPosition.Z 	+= ((CMovingPhysicalAgentComponent)parent.actor.GetMovingAgentComponent()).GetCapsuleHeight() * 0.6;
					
					parent.ShootProjectileAtPosition( 0, 30, targetPosition );
					
					targetPositionPost = currentPos + VecNormalize( targetPosition - currentPos  ) * 5;
					
					if ( parent.hitEffect == 'explosion_ulacile' )
					{
						parent.PlayEffect( parent.hitEffect );
					}
					else
					{
						parent.PlayEffect( parent.mainEffect );
					}
				}
				else
				{
					parent.ShootProjectileAtPosition( prAngle, parent.prSpeed, pos );
					//parent.Teleport( pos );
				}
			}
			
			
			Sleep( theTimer.timeDelta );
		}
	}
	
	entry function cancelFly()
	{
		parent.sound.Destroy();
		parent.StopEffect( parent.mainEffect );
		parent.DestroyAfter( 5 );
		parent.RemoveTag('spells_fireflies');
		
		GetMagicVigil().incrementFireFlies( false );
		
		if ( parent.victimHit )
		{
			if ( parent.hitEffect == 'shouldAttach' )
			{
				parent.DestroyAfter( 10 );
			}
			else
			if ( parent.hitEffect == 'explosion_ice' && !parent.leader )
			{
				parent.ShootProjectileAtPosition( 0, 5, targetPositionPost );
			}
			else
			if ( parent.hitEffect == 'explosion_ulacile' )
			{
				parent.DestroyEffect( parent.mainEffect );
				parent.ShootProjectileAtPosition( 0, 10, targetPositionPost );
			}
			else
			{
				parent.ShootProjectileAtPosition( 0, 5, targetPositionPost );
			}
		}
	}
	
	function checkQuantity()
	{
		var nodes		: array<CNode>;
		
		nodes.Clear();
		parent.RemoveTag('spells_fireflies_to_converge');
		theGame.GetNodesByTag('spells_fireflies_to_converge', nodes );
		SortNodesByDistance( parent.GetWorldPosition(), nodes );
		if ( nodes.Size() >= 4 )
		{
			convergeProjs( nodes );
		}
		else
		{
			parent.AddTag('spells_fireflies_to_converge');
		}
	}
	
	
	entry function convergeProjs( nodes : array<CNode> )
	{
		var i				: int;
	
		parent.StopProjectile();
		parent.leader = true;
	
		parent.projsTmp.Clear();
		for( i = 0; i < 4; i += 1 )
		{
			parent.projsTmp.PushBack( ((Gnosis_Firefly) nodes[i]) );
			((Gnosis_Firefly) nodes[i]).OnStopAndConverge( true, parent );
		}
		nodes.Clear();
		
		//parent.StopEffect( parent.mainEffect );
		
		Sleep( sleepBeforeConverge );
		
		parent.PlayEffect('ice_glow');
		parent.PlayEffect('ice_trail');
		
		Sleep( 1 );
		
		parent.StopEffect('ice_glow');
		if ( parent.actor && parent.actor.IsAlive() )
		{
			parent.SoundEvent("monster_golem_dao_cmb_swoosh_light");
		
			targetPosition 		= parent.actor.GetWorldPosition();
			targetPosition.Z 	+= ((CMovingPhysicalAgentComponent)parent.actor.GetMovingAgentComponent()).GetCapsuleHeight() * 0.6;
			currentPos			= parent.GetWorldPosition();
			targetPositionPost 	= currentPos + VecNormalize( targetPosition - currentPos  ) * 5;
			parent.ShootProjectileAtPosition( 0, 30, targetPosition /*+ Vector( 0, 0, 10 )*/, 20 );
			
			parent.comp.SetScale( Vector ( parent.iScaleX, parent.iScaleY, parent.iScaleZ ) );
			parent.PlayEffect('frozen');
		}
		else
		{
			OnContinueFlightLeader( true );
		}
	}
	
	event OnContinueFlightLeader( optional shoot : bool, optional speed : float, optional bPos : Vector )
	{
		ContinueFlightLeader( shoot, speed, bPos );
	}
	entry function ContinueFlightLeader( optional shoot : bool, speed : float, bPos : Vector )
	{
		var i 	: int;
	
		parent.leader = false;
		parent.forceWait = true;
		parent.AddTimer('forceWaitEnd', parent.forceWaitTime );
		for( i = 0; i < parent.projsTmp.Size(); i += 1 )
		{
			parent.projsTmp[i].OnStopAndConverge( false, , speed, bPos );
		}
		parent.projsTmp.Clear();
		parent.AddTag('spells_fireflies_to_converge');
		if ( shoot )
		{
			if ( speed != 0 )
			{
				parent.ShootProjectileAtPosition( 0, speed, bPos );
			}
			else
			{
				parent.ShootProjectileAtPosition( 0, 5, parent.GetWorldPosition() + VecRand2D() );
			}
		}
		
		parent.comp.SetScale( Vector ( 0, 0, 0 ) );
		parent.SoundEvent('monster_golem_dao_dialog_mv_fs_dirt');
		parent.DestroyEffect('frozen');
		parent.StopEffect('ice_trail');
		//parent.PlayEffect( parent.mainEffect );
		parent.PlayEffect( 'explosion_ice_real' );
		
			
		flying();
	}
	
	event OnStopAndConverge( val : bool, optional fParent : Gnosis_Firefly, optional speed : float, optional bPos : Vector )
	{
		if ( val )
		{
			breakFlight( fParent );
		}
		else
		{
			resumeFlight( speed, bPos );
		}
	}
	
	entry function breakFlight( fParent : Gnosis_Firefly )
	{
		parent.StopProjectile();
		parent.breakFlight = true;
		parent.RemoveTag('spells_fireflies_to_converge');
		parent.PlayEffect('ice_trail');
		Sleep( sleepBeforeConverge );
		parent.SoundEvent("sign_aard_warmup");
		parent.CreateAttachment( fParent );
		parent.StopAllEffectsAfter(0.5);
	}
	function resumeFlight( speed : float, bPos : Vector )
	{
		parent.AddTag('spells_fireflies_to_converge');
		parent.breakFlight = false;
		parent.forceWait = true;
		parent.AddTimer('forceWaitEnd', parent.forceWaitTime );
		parent.BreakAttachment();
		if ( speed != 0 )
		{
			parent.bouncing 		= true;
			parent.internalBouncing = true;
			parent.shootedAt 		= false;
			parent.AddTimer('bouncingOff',  parent.bounceTime );
			parent.AddTimer('internalBouncingOff', 0.1 );
		
			parent.ShootProjectileAtPosition( 0, speed, bPos );
		}
		else
		{
			parent.ShootProjectileAtPosition( 0, 5, parent.GetWorldPosition() + VecRand2D() );
		}
		parent.PlayEffect( parent.mainEffect );
		flying();
	}
	
	
}
function Spells_TraceFloor_Obstacles( currPosition, nextPosition : Vector ) : Vector
{
	var outPosition, outNormal, tempPosition1, tempPosition2 	: Vector;
	var collisions_stream 									: array<name>;
	
		collisions_stream.PushBack( 'Static' );		
		collisions_stream.PushBack( 'Door' );
		collisions_stream.PushBack( 'Terrain' );
		collisions_stream.PushBack( 'Dangles' );
		collisions_stream.PushBack( 'Foliage' );
		collisions_stream.PushBack( 'Destructible' );
		collisions_stream.PushBack( 'Water' );
		collisions_stream.PushBack( 'Boat' );
		collisions_stream.PushBack( 'BoatDocking' );
		collisions_stream.PushBack( 'Platforms' );
		collisions_stream.PushBack( 'Corpse' );
	
	tempPosition1 = currPosition;
	
	tempPosition2 = nextPosition;
	
	if ( theGame.GetWorld().StaticTrace( tempPosition1, tempPosition2, outPosition, outNormal, collisions_stream ) )
	{
		theGame.witcherLog.AddMessage("BACK");
		return currPosition + outNormal + VecRand2D();
	}
	
	return nextPosition;
}
