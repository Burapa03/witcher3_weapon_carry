exec function spells_resetEffectManager_debug()
{
	thePlayer.GotoState('spells_resetEffectManager_debug');
}

state spells_resetEffectManager_debug in CR4Player extends ExtendedMovable
{
	event OnEnterState( prevStateName : name )
	{
		delete parent.effectManager;
		
		parent.SetEffectManager();
		
		thePlayer.PopState();
	}
}


struct SpellsStreamsEffects
{
	var actor 			: CActor;
	var appliedTime 	: float;
	var appliedTime_add	: float;
};

struct SpellsItemsClues
{
	var source 			: CEntity;
	var effect 			: CEntity;
};

statemachine class W3MagicVigil extends CGameplayEntity
{
	var i 													: int;
	public var manual_aim_spells         				: array<name>;
	public var signskill 									: ESkill;
	public var spell_item_names_quickslot 				: array<name>;
	public var spell_item_names_trophy                  : array<name>;
	var manual_aim_spell									: name;
	var sett 												: SAnimatedComponentSlotAnimationSettings;
	var signtype 											: ESignType;
	var templatename 										: string;
	var spell_name 										: name;
	var alternate											: bool;
	var collisions_stream 								: array< name >;
	var magic_item_quickslot_name						: name;
	var magic_item_trophy_name							: name;
	var slot_name											: string;
	var hud 												: CR4ScriptedHud;
	var radialModule 										: CR4HudModuleRadialMenu;
	var rad_opened											: bool;
	var spellpower_final									: float;
	var stamina_cost										: float;
	var stamina_delay										: float;
	var hand_aim_direction 								: Vector;
	var hand_aim_position 								: Vector;
	var stream_hits										: array<CGameplayEntity>;	
	var	cannot_play_eff									: bool;
	var actor												: CActor;
	var state_name											: name;
	var check_cast_axii									: bool;
	var checkHeading 										: float;
	var playerToHeadingDist 								: float;
	var actor_attacker									: CActor;
	var is_in_custom_anim									: bool;
	var is_in_custom_anim_sword							: bool;
	var alt 												: int;
	var act_signtype 										: ESignType; 
	var damage_action_vigil								: W3DamageAction;
	var bloom_disabled									: bool;
	var is_inside_energy									: bool;
	var is_inside_veil									: bool;
	var hit_received                                		: bool;
	var slowdown_active									: bool;
	var storm_is_active									: bool;
	var sword_ring_active									: bool;
	var casting_sword_spell								: bool;
	var can_interrupt										: bool;
	var can_cast_rend_lukatiel							: bool;
	var deployedentspells									: W3AdvancedProjectile;
	var orig_speed_xbow, orig_angle_xbow				: float;
	var manual_aiming_active								: bool;
	var is_in_manual_aiming								: bool;
	var dodge_lock											: bool;
	var manual_aim_queue									: int;
	var prevcontextspells									: name;
	var drink_health_val									: float;
	var drink_health_val_act								: float;
	var dodge_effect, dodge_blood_add, dummy			: CEntity;
	var animspeedmult_dodge								: array<int>;
	var animspeedmult_attack								: array<int>;
	var animspeedmult_attack_val							: float;
	var animspeedmult_dodge_val							: float;
	var entities											: array<CEntity>;
	var current_attack 									: EBufferActionType;
	var spelltooltip										: bool;
	var overlayPopupRef  									: CR4OverlayPopup;
	var other_speed_mult									: float;
	var AdvPopupData										: BookPopupFeedback;
	var messageSpells 									: W3TutorialPopupData;
	var chosenString										: string;
	var filling_custom_spell_book						: bool;
	var custom_sigh_type									: ESignType;
	var cameralock_orig									: bool;
	var hardlock                                        	: bool;
	var anima_teleport									: name;
	var common_effect										: CEntity;
	var sleep_mod											: float;
	var tel_spell_active									: bool;
	var in_active_combat									: bool;
	var combat_stamp_start								: float;
	var is_inside_dancer_arena							: bool;
	var boneRotation 										: EulerAngles;
	var bonePosition 										: Vector;
	var effect												: CEntity;
	var vamp_effect_tel          							: CEntity;
	var vamp_smoke											: CEntity;
	var smoke_move											: Vector;
	var zeitgeist_dest									: Vector;
	var slow_id_harbinger									: int;
	var harbinger_finished								: bool;
	var ardent_action										: bool;
	var slow_id_ardent									: int;
	var swordless_walk_interrupt							: bool;
	var can_interrupt_newroll							: bool;
	var use_adrenaline_cast								: bool;
	var sp_stream_effects									: array<SpellsStreamsEffects>;
	var staticCam0Pos, staticCam1Pos, staticCam2Pos	: Vector;
	var staticCam0Rot, staticCam1Rot, staticCam2Rot	: EulerAngles;
	var test_envs											: array<int>;
	var scatter											: bool;
	var voiceId0, voiceId1								: int;
	var tombs												: array< CEntity >;
	var should_enable_hud									: bool;
	var timeToCam1, timeToCam2, endCamTime				: float;
	var skeletonReScaled									: bool;
	var scXstep, scYstep, scZstep						: float;
	var scX, scY, scZ, scaleTime							: float;
	var vectorScale, vectorOriginal						: Vector;
	var vectorCurrent, vectorStep						: Vector;
	var spellsHRT											: float;
	var internalRestriction								: bool;
	var cancelInputRegistered							: bool;
	var tempPreAttackAnimData							: CPreAttackEventData;
	var spellsStringStruct								: SpellsStringsSC;
	var customBehName										: name;
	var performingDodge									: bool;
	var BloodMoonValerieStream							: BloodMoonValerieStreamMain;
	
	var PREV_magic_item_quickslot_name					: name;				// NEXTGEN
	var spelladvtooltip									: bool;				// NEXTGEN
	var lastSelectedSpellItem 							: SItemUniqueId;		// NEXTGEN
	
	var slot1												: string;
	var slot2												: string;
	
	var lukatielSpawner									: bool;
	
	function setLukatielSpawner( val : bool )
	{
		lukatielSpawner = val;
	}
	
	function setStateName( n : name )
	{
		state_name = n;
	}
	
	function set_tempPreAttackAnimData( info : CPreAttackEventData ) 
	{
		tempPreAttackAnimData = info;
	}
	
	function setCancelInputRegistered( val : bool )
	{
		cancelInputRegistered = val;
	}
	
	function scaleForeignAnim( x : float , y : float , z : float, blend : float, optional revert : bool )
	{
		scaleTime = blend;
		
		vectorScale.X = x;
		vectorScale.Y = y;
		vectorScale.Z = z;
		
		if ( !revert )
		{
			vectorCurrent.X = 1;
			vectorCurrent.Y = 1;
			vectorCurrent.Z = 1;
		}
		
		AddTimer('scaleForeignAnimTimer', 0.000001, true );
	}
	
	timer function scaleForeignAnimTimer( deltaTime : float , id : int)
	{
		var step, velocity 		: Vector;
			
		DampVectorConst( vectorCurrent, vectorScale, scaleTime, deltaTime );
		
		thePlayer.GetRootAnimatedComponent().SetScale( vectorCurrent );
		
		if ( 
			AbsF( vectorCurrent.X - vectorScale.X ) <= 0.0001 &&
			AbsF( vectorCurrent.Y - vectorScale.Y ) <= 0.0001 &&
			AbsF( vectorCurrent.Z - vectorScale.Z ) <= 0.0001 
			)
		{
			RemoveTimer( 'scaleForeignAnimTimer' );
			skeletonReScaled = true;
		}
	}
	timer function scaleForeignAnimTimer_Cancel( deltaTime : float , id : int)
	{
		RemoveTimer('scaleForeignAnimTimer');
	}
	function showCurrSc()
	{
	}
	
	function rtombs( distance : float, quantity : int, range : float )
	{
		var tomb 			: CEntity;
		var candle			: CEntity;
		var pos 			: Vector;
		var rot 			: EulerAngles;
		var skip			: bool;
		var tnames			: array< string >;
		
		tnames.Clear();
		tnames.PushBack("dlc\bob\data\environment\decorations\gameplay\generic\stone\gravestones\entities\bob_tombstone_01.w2ent");
		tnames.PushBack("dlc\bob\data\environment\decorations\gameplay\generic\stone\gravestones\entities\bob_tombstone_02.w2ent");
		tnames.PushBack("dlc\bob\data\environment\decorations\gameplay\generic\stone\gravestones\entities\bob_tombstone_03.w2ent");
		tnames.PushBack("dlc\bob\data\environment\decorations\gameplay\generic\stone\gravestones\entities\bob_tombstone_04.w2ent");
		tnames.PushBack("dlc\bob\data\environment\decorations\gameplay\generic\stone\gravestones\entities\bob_tombstone_05.w2ent");
		tnames.PushBack("dlc\bob\data\environment\decorations\gameplay\generic\stone\gravestones\entities\bob_tombstone_06.w2ent");
		tnames.PushBack("dlc\bob\data\environment\decorations\gameplay\generic\stone\gravestones\entities\bob_tombstone_07.w2ent");
		tnames.PushBack("dlc\bob\data\environment\decorations\gameplay\generic\stone\gravestones\entities\bob_tombstone_08.w2ent");
		tnames.PushBack("dlc\bob\data\environment\decorations\gameplay\generic\stone\gravestones\entities\bob_tombstone_01_overgrown.w2ent");
		tnames.PushBack("dlc\bob\data\environment\decorations\gameplay\generic\stone\gravestones\entities\bob_tombstone_02_overgrown.w2ent");
		tnames.PushBack("dlc\bob\data\environment\decorations\gameplay\generic\stone\gravestones\entities\bob_tombstone_03_overgrown.w2ent");
		tnames.PushBack("dlc\bob\data\environment\decorations\gameplay\generic\stone\gravestones\entities\bob_tombstone_04_overgrown.w2ent");
		
		
		
		tombs.Clear();
			
		candle = theGame.CreateEntity
		( (CEntityTemplate)LoadResource("dlc\magicspellsrev\data\scattering\gravewarden\candleholder_spells.w2ent", true), 
		TraceFloor( Vector( 1273.45, 1549.9, 4) ), EulerAngles( 0, -170, 0 ) );
		candle.Teleport( candle.GetWorldPosition() + Vector( 0, 0, 1.9 ) );
		tombs.PushBack( candle );
		candle.AddTag('spells_testing_entity');
		
		tomb = theGame.CreateEntity
		( (CEntityTemplate)LoadResource("dlc\bob\data\gameplay\container_definitions\ep2_loot_catacombs__skeleton_impaled.w2ent", true), 
		TraceFloor( Vector( 1273.45, 1549.9, 4) ), EulerAngles( 0, -170, 0 ) );
		tomb.Teleport( tomb.GetWorldPosition() + Vector( 0, 0, 1.4 ) );
		tombs.PushBack( tomb );
		tomb.AddTag('spells_testing_entity');
		
		
		
		tomb = theGame.CreateEntity
		( (CEntityTemplate)LoadResource("dlc\magicspellsrev\data\scattering\gravewarden\candleholder_spells.w2ent", true), 
		TraceFloor( candle. GetWorldPosition() - candle.GetWorldForward()*1.5 + candle.GetWorldRight()*1.5 ), EulerAngles( 0, -170 -60, 0 ) );
		tomb.Teleport( tomb.GetWorldPosition() + Vector( 0, 0, 1.9 ) );
		tombs.PushBack( tomb );
		tomb.AddTag('spells_testing_entity');
		tomb = theGame.CreateEntity
		( (CEntityTemplate)LoadResource("dlc\magicspellsrev\data\scattering\gravewarden\candleholder_spells.w2ent", true), 
		TraceFloor( candle. GetWorldPosition() - candle.GetWorldForward()*1.5 - candle.GetWorldRight()*1.5 ), EulerAngles( 0, -170 +60, 0 ) );
		tomb.Teleport( tomb.GetWorldPosition() + Vector( 0, 0, 1.9 ) );
		tombs.PushBack( tomb );
		tomb.AddTag('spells_testing_entity');
			
		for( i=0; i<1000; i+=1 )
		{
			skip = false;

			rot.Roll = 0; rot.Pitch = 0;	rot.Yaw = RandRange(360,1);
			//pos = thePlayer.GetWorldPosition();
			pos =  Vector( 1266.4, 1557.0, 5 );
			pos.X += RandRangeF( range, range*-1 );
			pos.Y += RandRangeF( range, range*-1 );
			pos = find_position_spells( pos );
			
			/*
			if ( VecDistanceSquared2D( thePlayer.GetWorldPosition(), pos ) <= 7 || test_second_distance_fail( distance, pos ) )
			{
				continue;
			}
			*/
			/*
			if ( 	VecDistance2D( Vector(1264.6, 1568, 6), pos ) <= 3 
				|| 	VecDistance2D( Vector(1264.1, 1563, 5), pos ) <= 3 
				|| 	VecDistance2D( Vector(1263.1, 1558, 5), pos ) <= 3 
				|| 	VecDistance2D( Vector(1269.9, 1557.3, 4.2), pos ) <= 3 
				|| 	VecDistance2D( Vector(1273.9, 1552.8, 4 ), pos ) <= 3
				|| 	VecDistance2D( Vector(1272, 1556.1, 4 ), pos ) <= 3
				|| 	VecDistance2D( Vector(1268, 1559.9, 4 ), pos ) <= 3
				|| 	VecDistance2D( Vector(1264.5, 1570.2, 5 ), pos ) <= 3
				|| 	VecDistance2D( Vector(1274, 1549.2, 4 ), pos ) <= 3
				|| 	test_second_distance_fail( distance, pos ) )
			{
				continue;
			}
			*/
			if ( 	VecDistance2D( Vector(1265.0, 1569.0, 6), pos ) <= 2 
				|| 	VecDistance2D( Vector(1262.4, 1565.1, 5), pos ) <= 2

				|| 	VecDistance2D( Vector(1262.8, 1566.9, 5), pos ) <= 2 
				|| 	VecDistance2D( Vector(1260.8, 1563.9, 5), pos ) <= 2 
				
				|| 	VecDistance2D( Vector(1266.4, 1557.0, 5), pos ) <= 2 
				
				|| 	VecDistance2D( Vector(1259.7, 1561.2, 5), pos ) <= 2 
				|| 	VecDistance2D( Vector(1257.4, 1558.3, 5), pos ) <= 2 
				|| 	VecDistance2D( Vector(1259.6, 1556.0, 5), pos ) <= 2 
				|| 	VecDistance2D( Vector(1261.9, 1554.3, 5), pos ) <= 2 
				|| 	VecDistance2D( Vector(1264.8, 1556.1, 5), pos ) <= 2 
				|| 	VecDistance2D( Vector(1267.8, 1558.7, 5), pos ) <= 2 
				|| 	VecDistance2D( Vector(1271.0, 1560.9, 5), pos ) <= 2
				|| 	VecDistance2D( Vector(1272.6, 1557.5, 5), pos ) <= 2
				|| 	VecDistance2D( Vector(1272.9, 1554.1, 5), pos ) <= 5
				|| 	VecDistance2D( Vector(1273.5, 1549.9, 4), pos ) <= 2
				
				|| 	VecDistance2D( Vector(1264.6, 1570.8, 6), pos ) <= 2
				|| 	VecDistance2D( Vector(1263.7, 1572.6, 7), pos ) <= 2
				
				
				|| 	test_second_distance_fail( distance, pos ) )
			{
				continue;
			}
			tomb = theGame.CreateEntity( (CEntityTemplate)LoadResource(tnames[ RandRange( 11,0 ) ], true) ,pos, rot );
			//tomb.PlayEffect('glow');
			tombs.PushBack( tomb );
			tomb.AddTag('spells_testing_entity');
			
			if ( tombs.Size() >= quantity )
			{
				break;
			}
			
		}
	}
	
	function test_second_distance_fail( distance : float, pos : Vector ) : bool
	{
		var z				: int;
		var res				: bool;
		
		res = false;
		
		if ( tombs.Size() > 0 )
		{
			for( z=0; z<tombs.Size(); z+=1 )
			{
				if ( VecDistanceSquared2D( pos, tombs[z].GetWorldPosition() ) <= distance*distance )
				{
					res = true;
				}
			}
		}
		
		return res;
	}
	
	function set_test_env( value : int )
	{
		test_envs.PushBack(value);
	}
	function clear_test_env()
	{
		test_envs.Clear();
	}
	
	function twovoicelines( id0, id1 : int, time : float )
	{
		voiceId0 = id0;
		voiceId1 = id1;
		thePlayer.PlayLine( id0, true );
		AddTimer('second_voice_line', time );
	}
	timer function second_voice_line( deltaTime : float , id : int)
	{
		thePlayer.PlayLine( voiceId1, true );
	}
	
	function vigilscene( time : float, time2 : float, endtime : float )
	{
		var camerastat			: CStaticCamera;
	
		timeToCam1 = time;
		timeToCam2 = time2;
		endCamTime = endtime;
	
		camerastat = (CStaticCamera)theGame.CreateEntity( getQSSpawner().CommonSpells.camera_cust, staticCam0Pos, staticCam0Rot );
		camerastat.deactivationDuration = 0;
		camerastat.activationDuration = 0;
		camerastat.fadeStartDuration = 0;
		camerastat.fadeEndDuration = 0;
		camerastat.DestroyAfter(20);
		camerastat.Run();
		
		vigil_scene_transition();
	}
	function vigil_scene_transition()
	{
		var camerastat			: CStaticCamera;
	
		camerastat = (CStaticCamera)theGame.CreateEntity( getQSSpawner().CommonSpells.camera_cust, staticCam1Pos, staticCam1Rot );
		camerastat.deactivationDuration = 0;
		camerastat.activationDuration = timeToCam1;
		camerastat.fadeStartDuration = 0;
		camerastat.fadeEndDuration = 0;
		camerastat.DestroyAfter(20);
		camerastat.Run();
		camerastat.AddTag('stat_cam_testing_scam');
		
		AddTimer('vigil_scene_transition_next', timeToCam1 );
	}
	timer function vigil_scene_transition_next( deltaTime : float , id : int )
	{
		var camerastat			: CStaticCamera;
	
		if ( timeToCam2 != 0 )
		{
			camerastat = (CStaticCamera)theGame.CreateEntity( getQSSpawner().CommonSpells.camera_cust, staticCam2Pos, staticCam2Rot );
			camerastat.deactivationDuration = 0;
			camerastat.activationDuration = timeToCam2;
			camerastat.fadeStartDuration = 0;
			camerastat.fadeEndDuration = 0;
			camerastat.DestroyAfter(20);
			camerastat.Run();
		}
		AddTimer('vigil_scene_transition_time', timeToCam2 + endCamTime );
	}
	timer function vigil_scene_transition_time( deltaTime : float , id : int )
	{
		theGame.GetGameCamera().Activate( 0.5 );
	}
	function showposrot( val : int )
	{
		if ( val == 0 )
		{
			theGame.GetGuiManager().ShowUserDialogAdv(0, "pos rot", 
				staticCam0Pos.X + " | " + staticCam0Pos.Y + " | " + staticCam0Pos.Z
			+ 	"<br/><br/>" 
			+ 	staticCam0Rot.Roll + " | " + staticCam0Rot.Pitch + " | " + staticCam0Rot.Yaw
			, false, UDB_Ok);
		}
		else
		if ( val == 1 )
		{
			theGame.GetGuiManager().ShowUserDialogAdv(0, "pos rot", 
				staticCam1Pos.X + " | " + staticCam1Pos.Y + " | " + staticCam1Pos.Z
			+ 	"<br/><br/>" 
			+ 	staticCam1Rot.Roll + " | " + staticCam1Rot.Pitch + " | " + staticCam1Rot.Yaw
			, false, UDB_Ok);
		}
		else
		{
			theGame.GetGuiManager().ShowUserDialogAdv(0, "pos rot", 
				staticCam2Pos.X + " | " + staticCam2Pos.Y + " | " + staticCam2Pos.Z
			+ 	"<br/><br/>" 
			+ 	staticCam2Rot.Roll + " | " + staticCam2Rot.Pitch + " | " + staticCam2Rot.Yaw
			, false, UDB_Ok);
		}
	}
	function setstaticCam0Pos( val : Vector )
	{
		staticCam0Pos = val;
	}
	function setstaticCam1Pos( val : Vector )
	{
		staticCam1Pos = val;
	}
	function setstaticCam2Pos( val : Vector )
	{
		staticCam2Pos = val;
	}
	function setstaticCam0Rot( val : EulerAngles )
	{
		staticCam0Rot = val;
	}
	function setstaticCam1Rot( val : EulerAngles )
	{
		staticCam1Rot = val;
	}
	function setstaticCam2Rot( val : EulerAngles )
	{
		staticCam2Rot = val;
	}
	timer function stop_static_cam_test( deltaTime : float , id : int)
	{
		theGame.GetGameCamera().Activate( 0.5 );
	}
	
	function teststcam( X, Y, Z : float )
	{
		var pos 				: Vector;
		var rot					: EulerAngles;
		var camerastat			: CStaticCamera;
	
		pos.X = X;
		pos.Y = Y;
		pos.Z = Z;
		
		rot.Roll = StringToInt( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_main', 'debug_rot_roll' ) );
		rot.Pitch = StringToInt( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_main', 'debug_rot_pitch' ) );
		rot.Yaw = StringToInt( theGame.GetInGameConfigWrapper().GetVarValue( 'magic_spells_main', 'debug_rot_yaw' ) );
			
		camerastat = (CStaticCamera)theGame.CreateEntity( getQSSpawner().CommonSpells.camera_cust, pos, rot );
		camerastat.deactivationDuration = 0.5;
		camerastat.activationDuration = 0.5;
		camerastat.fadeStartDuration = 0.5;
		camerastat.fadeEndDuration = 0.5;
		camerastat.AddTag('stat_cam_clue_spell');
		camerastat.DestroyAfter(3);
		camerastat.Run();
		
		AddTimer('stop_static_cam_test', 2 );
	}
	
	public function SpellsStreamEffectCalc( actor : CActor, dt : float, threshold : float, optional threshold_add : float ) : bool
	{
		var tmpVars				: SpellsStreamsEffects;		
		var j, z				: int;
		var has_actor			: bool;
		var result				: bool;
		
		if ( !actor )
		{
			return false;
		}
		
		result = false;
		has_actor = false;
		
		for ( j=0; j<sp_stream_effects.Size(); j+=1 )
		{
			if( sp_stream_effects[j].actor == actor )
			{
				has_actor = true;
				
				if ( threshold_add > 0 )
				{
					sp_stream_effects[j].appliedTime_add += dt;
					if ( sp_stream_effects[j].appliedTime_add >= threshold_add )
					{
						//theGame.witcherLog.AddMessage( "<font size=\"40\">" + "threshold_add = " + sp_stream_effects[j].appliedTime_add + "</font>" );
						
						sp_stream_effects[j].appliedTime_add -= threshold_add;
						result = true;
					}
				}
				else
				{
					sp_stream_effects[j].appliedTime += dt;
					if ( sp_stream_effects[j].appliedTime >= threshold )
					{
						//theGame.witcherLog.AddMessage( "<font size=\"40\">" + "threshold = " + sp_stream_effects[j].appliedTime + "</font>" );
						
						sp_stream_effects[j].appliedTime -= threshold;
						result = true;
					}
				}
				
				break;
			}
		}
		
		if ( !has_actor )
		{
			tmpVars.actor = actor;
			if ( threshold_add > 0 )
			{
				tmpVars.appliedTime_add = dt;
			}
			else
			{
				tmpVars.appliedTime = dt;
			}
			sp_stream_effects.PushBack(tmpVars);
		}
		
		return result;
	}
	
	function set_anima_teleport( value : name )
	{
		anima_teleport = value;
	}
	
	event OnSpawned( spawnData : SEntitySpawnData )
	{
		//scatter = false;
		scatter = true;
		
		collisions_stream.Clear();
		collisions_stream.PushBack( 'Static' );		
		collisions_stream.PushBack( 'Door' );
		collisions_stream.PushBack( 'Terrain' );
		collisions_stream.PushBack( 'Dangles' );
		collisions_stream.PushBack( 'Foliage' );
		collisions_stream.PushBack( 'Destructible' );
		collisions_stream.PushBack( 'RigidBody' );
		collisions_stream.PushBack( 'Water' );
		collisions_stream.PushBack( 'Boat' );
		collisions_stream.PushBack( 'BoatDocking' );
		collisions_stream.PushBack( 'Platforms' );
		collisions_stream.PushBack( 'Corpse' );
		collisions_stream.PushBack( 'Projectile' );
		collisions_stream.PushBack( 'ParticleCollider' ); 
		collisions_stream.PushBack( 'Ragdoll' ); 
		
		spell_item_names_quickslot.Clear();
		spell_item_names_quickslot.PushBack( 'weight_tome' );
		spell_item_names_quickslot.PushBack( 'slow_tome' );
		spell_item_names_quickslot.PushBack( 'safe_tome' );
		spell_item_names_quickslot.PushBack( 'distance_tome' );
		spell_item_names_quickslot.PushBack( 'permafrost_tome' );
		spell_item_names_quickslot.PushBack( 'knockdown_tome' );
		spell_item_names_quickslot.PushBack( 'elaxii_tome' );
		spell_item_names_quickslot.PushBack( 'fireyrden_tome' );
		spell_item_names_quickslot.PushBack( 'teleport_tome' );
		spell_item_names_quickslot.PushBack( 'poisonyrden_tome' );
		spell_item_names_quickslot.PushBack( 'fgolem_tome' );
		spell_item_names_quickslot.PushBack( 'igolem_tome' );
		spell_item_names_quickslot.PushBack( 'necro_tome' );
		spell_item_names_quickslot.PushBack( 'ghost_tome' );
		spell_item_names_quickslot.PushBack( 'witch_tome' );
		spell_item_names_quickslot.PushBack( 'black_tome' );
		
		spell_item_names_trophy.Clear();
		spell_item_names_trophy.PushBack( 'gwin_tome' );
		spell_item_names_trophy.PushBack( 'neverwinter_tome' );
		spell_item_names_trophy.PushBack( 'fire2_tome' );
		spell_item_names_trophy.PushBack( 'sword_tome' );
		spell_item_names_trophy.PushBack( 'vampire_tome' );
		spell_item_names_trophy.PushBack( 'spelltome_doll' );
		spell_item_names_trophy.PushBack( 'assassin_tome' );
		spell_item_names_trophy.PushBack( 'aardslow_tome' );
		spell_item_names_trophy.PushBack( 'iceblast_tome' );
		spell_item_names_trophy.PushBack( 'meteorice_tome' );
		spell_item_names_trophy.PushBack( 'meteorfire_tome' );
		spell_item_names_trophy.PushBack( 'invisible_tome' );
		
		
		vigil_register_events( false );
		
		spellsStringStruct = initSpellsStringsSC();
		
		//  ¯\_(ツ)_/¯
		theGame.SetTimeScale( 0.7 , theGame.GetTimescaleSource(ETS_DebugInput), theGame.GetTimescalePriority(ETS_DebugInput));
		theGame.RemoveTimeScale(theGame.GetTimescaleSource(ETS_DebugInput));
		//  ¯\_(ツ)_/¯
		
		alternate = false;
		
		rad_opened = false;
		spelltooltip = false;
		spelladvtooltip = false;		// NEXTGEN
		
		other_speed_mult = 0;
		
		is_in_custom_anim = false;
		is_in_custom_anim_sword = false;
		
		filling_custom_spell_book = false;
		
		bloom_disabled = false;
		
		is_inside_energy = false;
		
		is_inside_dancer_arena = false;
		
		is_inside_veil = false;
		
		hit_received = false;
		
		slowdown_active = false;
		
		storm_is_active = false;
		
		casting_sword_spell = false;
		
		can_interrupt = false;
		
		manual_aiming_active = false;
		is_in_manual_aiming = false;
		
		manual_aim_queue = 0;
		
		can_cast_rend_lukatiel = false;
		
		AddTimer( 'checking_everything', 0.1, true );
		
		//AddTimer( 'debug_slow_yrden', 0.01, true );
		
		sett.blendIn = 1.0f;
		sett.blendOut = 1.0f;
		
		sleep_mod = 1;
		
		tel_spell_active = false;
		
		combat_stamp_start = -1;
		
		spells_em_bolt_cr();
		
		slot1 = "slot3";
		slot2 = "slot4";
		if ( Spells_VladUi() )
		{
			slot1 = "slot1";
			slot2 = "slot2";
		}
		
		if ( !scatter )
		{
			this.GotoState('Vigil_scattering_items');
		}
		else
		{
			this.GotoState('Vigil_Dreaming');
		}
	}
	
	function vigil_register_events( remove : bool )
	{
		if ( remove )
		{
			theInput.UnregisterListener( this, 				'CastMagicSpell' );
			theInput.UnregisterListener( this, 				'CastMagicSpellHold' );
			theInput.UnregisterListener( this, 				'SpellsManual' );
			theInput.UnregisterListener( this, 				'SpellsManualShoot' );
			theInput.UnregisterListener( this, 				'Spellshud' );
			theInput.UnregisterListener( this, 				'SpellshudHold' );
			theInput.UnregisterListener( this, 				'CastMagicSpellSpecial' );
			theInput.UnregisterListener( this, 				'CbtRoll' );
		
			thePlayer.RemoveAnimEventChildCallback(this,	'axii_ready' );
			thePlayer.RemoveAnimEventChildCallback(this,	'axii_alternate_ready' );
			thePlayer.RemoveAnimEventChildCallback(this,	'yrden_draw_ready' );
			thePlayer.RemoveAnimEventChildCallback(this,	'cast_begin' );
			thePlayer.RemoveAnimEventChildCallback(this,	'cast_throw' );
			thePlayer.RemoveAnimEventChildCallback(this,	'cast_end' );
			thePlayer.RemoveAnimEventChildCallback(this,	'PerformMagicAttack' );
			thePlayer.RemoveAnimEventChildCallback(this,	'Dodge' );
			thePlayer.RemoveAnimEventChildCallback(this,	'FinishSpecialHeavyAttack' );
			GetWitcherPlayer().RemoveAnimEventChildCallback(this,	'ProjectileThrow' );
		}
	
		theInput.RegisterListener( this, 	'OnCastSpell', 				'CastMagicSpell' );
		theInput.RegisterListener( this, 	'OnCastSpellsHold', 		'CastMagicSpellHold' );
		theInput.RegisterListener( this, 	'OnStartManualAiming', 		'SpellsManual' );
		theInput.RegisterListener( this, 	'OnShootManualAiming',  	'SpellsManualShoot' );
		theInput.RegisterListener( this, 	'OnRadialTooltip', 			'Spellshud' );
		theInput.RegisterListener( this, 	'OnRadialTooltipAdv', 		'SpellshudHold' );
		theInput.RegisterListener( this, 	'OnCastMagicSpellSpecial', 	'CastMagicSpellSpecial' );
		//theInput.RegisterListener( this, 	'OnNewRollSpells', 			'CbtRoll' );
		
		thePlayer.AddAnimEventChildCallback(this,	'axii_ready',						'OnCastSpellAnimation');
		thePlayer.AddAnimEventChildCallback(this,	'axii_alternate_ready',				'OnCastSpellAnimation');
		thePlayer.AddAnimEventChildCallback(this,	'yrden_draw_ready',					'OnCastSpellAnimation');
		thePlayer.AddAnimEventChildCallback(this,	'cast_begin',						'OnCastSpellAnimation');
		thePlayer.AddAnimEventChildCallback(this,	'cast_throw',						'OnCastSpellAnimation');
		thePlayer.AddAnimEventChildCallback(this,	'cast_end',							'OnCastSpellAnimation');
		thePlayer.AddAnimEventChildCallback(this,	'PerformMagicAttack',				'OnCastSpellAnimationCustom');
		thePlayer.AddAnimEventChildCallback(this,	'Dodge',							'OnDodgeAnimation');
		thePlayer.AddAnimEventChildCallback(this,	'FinishSpecialHeavyAttack',			'OnCastSpellSpecialSwordHeavy');
		GetWitcherPlayer().AddAnimEventChildCallback(this,	'ProjectileThrow',			'OnCastSpellProjectileThrow');
	}
	
	function spells_watch_xbow()
	{
		if ( thePlayer.rangedWeapon.GetCurrentStateName() != 'State_WeaponWait' )
		{
			if ( check_bolts_spells() )
			{
				deployedentspells = thePlayer.rangedWeapon.GetDeployedEntity();
			}
		}
	}
	
	event OnCastSpellProjectileThrow( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
	{
		if ( thePlayer.GetInventory().IsItemCrossbow( thePlayer.GetInventory().GetItemFromSlot('l_weapon') ) )
		{	
			if( thePlayer.HasBuff( EET_LukatielSword ) ) 
			{
				if ( theGame.GetInGameConfigWrapper().GetVarValue('magic_spells_main', 'enable_crossbow_effects') )
				{
					crossbow_shoot_lukatiel(deployedentspells);
				}
			}
		}
	}
	
	event OnCastSpellSpecialSwordHeavy( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
	{
		if ( animEventType == AET_DurationStart )
		{	
			if( thePlayer.HasBuff( EET_LukatielSword ) ) 
			{
				signtype = GetWitcherPlayer().GetEquippedSign();
				create_sword_rend_n_spells_effects( signtype, 1.7 );
				can_cast_rend_lukatiel = true;
			}
			
			if( SPGetVampiricFlame_1() ) 
			{
				if ( !theSound.SoundIsBankLoaded("monster_golem_ifryt.bnk") )
				{
					theSound.SoundLoadBank( "monster_golem_ifryt.bnk", true );
				}
			}
			if( SPGetUlacileBlade_1() ) 
			{
				if ( !theSound.SoundIsBankLoaded("magic_man_mage.bnk") )
				{
					theSound.SoundLoadBank( "magic_man_mage.bnk", true );
				}
				if ( !theSound.SoundIsBankLoaded("magic_yennefer.bnk") )
				{
					theSound.SoundLoadBank( "magic_yennefer.bnk", true );
				}
			}
			if( SPGetIceBlade_1() ) 
			{
				if ( !theSound.SoundIsBankLoaded("monster_nazair_guard.bnk") )
				{
					theSound.SoundLoadBank( "monster_nazair_guard.bnk", true );
				}
				if ( !theSound.SoundIsBankLoaded("monster_wildhunt_minion.bnk") )
				{
					theSound.SoundLoadBank( "monster_wildhunt_minion.bnk", true );
				}
			}
			if( SPGetWinterBlade_1() ) 
			{
			}
		}
	}
	
	
	event OnCbtDodgeSpells( action : SInputAction )
	{
		if ( IsPressed(action) && GetCurrentStateName() != 'Spell_New_Roll' )
		{
			if ( can_interrupt_custom_spells() )
			{
				thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT' );
				this.PushState( 'Vigil_Dreaming' );
				if ( GetMagicAddCombat().active )
				{
					GetMagicAddCombat().OnAttackInterrupt();
				}
				this.AddTimer( 'spells_dodge', 0.01f);
			}
			
			if ( alternate )
			{
				this.PushState( 'Vigil_Dreaming' );
				this.AddTimer( 'spells_dodge', 0.01f);
			}
		}
	}
	
	event OnCbtRollSpells( action : SInputAction )
	{
		if ( IsPressed(action) && GetCurrentStateName() == 'Spell_New_Roll' && can_interrupt_newroll )
		{
			cancel_new_roll( true );
			this.AddTimer( 'spells_roll', 0.01f );
		}
		else
		if ( IsPressed(action) && GetCurrentStateName() != 'Spell_New_Roll' )
		{
			if ( can_interrupt_custom_spells() )
			{
				thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT' );
				this.PushState( 'Vigil_Dreaming' );
				if ( GetMagicAddCombat().active )
				{
					GetMagicAddCombat().OnAttackInterrupt();
				}
				this.AddTimer( 'spells_roll', 0.01f);
			}
		
			if ( alternate )
			{
				this.PushState( 'Vigil_Dreaming' );
				this.AddTimer( 'spells_roll', 0.01f);
			}
		}
	}
	
	event OnLockAndGuardSpells( action : SInputAction )
	{
		if ( IsPressed(action) )
		{
			if ( GetCurrentStateName() == 'Spell_New_Roll' )
			{
				cancel_new_roll();
				
				if ( is_holding_sword_spells( true ) || is_holding_sword_spells( false ) )
				{
					if ( thePlayer.bLAxisReleased )
						thePlayer.ResetRawPlayerHeading();
					
					thePlayer.AddCounterTimeStamp(theGame.GetEngineTime());	
					thePlayer.SetGuarded(true);				
					thePlayer.OnPerformGuard();
				}
			}
			else
			if ( alternate || can_interrupt_custom_spells() )
			{
				if ( is_in_custom_anim )
				{
					thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT' );
					if ( GetMagicAddCombat().active )
					{
						GetMagicAddCombat().OnAttackInterrupt( true );
					}
				}
				
				this.PushState( 'Vigil_Dreaming' );
				
				if ( is_holding_sword_spells() )
				{
					if ( thePlayer.bLAxisReleased )
						thePlayer.ResetRawPlayerHeading();
					
					thePlayer.AddCounterTimeStamp(theGame.GetEngineTime());	
					thePlayer.SetGuarded(true);				
					thePlayer.OnPerformGuard();
				}
			}
		}
	}
	
	event OnCbtAttackLightSpells( action : SInputAction )
	{
		if ( IsPressed(action) )
		{
			if ( can_interrupt_custom_spells() || alternate )
			{
				//theGame.witcherLog.AddMessage("OnCbtAttackLightSpells");
				
				if ( GetCurrentStateName() == 'Spell_New_Roll' )
				{
					cancel_new_roll();
				}
				else
				{
					thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT' );
					this.PushState( 'Vigil_Dreaming' );
				}
				this.AddTimer( 'spells_attacklight', 0.01f);
			}
		}
	}
	event OnCbtAttackLightSpells2( action : SInputAction )
	{
		if ( IsPressed(action) )
		{
			if ( can_interrupt_custom_spells() || alternate )
			{
				//theGame.witcherLog.AddMessage("OnCbtAttackLightSpells2");
				
				if ( GetCurrentStateName() == 'Spell_New_Roll' )
				{
					cancel_new_roll();
				}
				else
				{
					thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT' );
					this.PushState( 'Vigil_Dreaming' );
				}
				this.AddTimer( 'spells_attacklight', 0.01f);
			}
		}
	}
	timer function spells_attacklight( deltaTime : float , id : int)
	{
		if ( !GetArdatBow().ardat_bow_active )
		{
			if ( is_holding_sword_spells() )
			{
				if ( GetMagicAddCombat().active )
				{
					GetMagicAddCombat().OnEventMCombatLightAttack();
				}
				else
				{
					thePlayer.SetupCombatAction( EBAT_LightAttack, BS_Pressed );
				}
			}
		}
		else
		{
			GetArdatBow().OnArdatLightAttack_roll();
		}
	}
	
	event OnCbtAttackHeavySpells( action : SInputAction )
	{
		if ( IsPressed(action) )
		{
			if ( can_interrupt_custom_spells() || alternate )
			{
				if ( GetCurrentStateName() == 'Spell_New_Roll' )
				{
					cancel_new_roll();
				}
				else
				{
					thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT' );
					this.PushState( 'Vigil_Dreaming' );
				}
				this.AddTimer( 'spells_attackheavy', 0.01f);
			}
		}
	}
	event OnCbtAttackHeavySpells2( action : SInputAction )
	{
		if ( IsPressed(action) )
		{
			if ( can_interrupt_custom_spells() || alternate )
			{
				if ( GetCurrentStateName() == 'Spell_New_Roll' )
				{
					cancel_new_roll();
					
					//theGame.witcherLog.AddMessage("<font size=\"40\">" + "OnCbtAttackHeavySpells2   " + "</font>"  ); // debug
				}
				else
				{
					thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT' );
					this.PushState( 'Vigil_Dreaming' );
				}
				this.AddTimer( 'spells_attackheavy', 0.01f);
			}
		}
	}
	timer function spells_attackheavy( deltaTime : float , id : int)
	{
		if ( !GetArdatBow().ardat_bow_active )
		{
			if ( is_holding_sword_spells() )
			{
				if ( GetMagicAddCombat().active )
				{
					GetMagicAddCombat().OnEventMCombatHeavyAttack();
				}
				else
				{
					thePlayer.SetupCombatAction( EBAT_HeavyAttack, BS_Released );
				}
			}
		}
		else
		{
			GetArdatBow().OnArdatHeavyAttack_roll();
		}
	}
	
	
	event OnCastSpellAnimationCustom( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
	{
	}
	
	var isInSpecialDodge	: bool;
	event OnDodgeAnimation( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
	{
		if ( animEventType == AET_DurationStart )
		{	
			RemoveTimer('tellDodgeEnd');
			performingDodge = true;
			AddTimer('tellDodgeEnd', 1.5 );
			//theGame.witcherLog.AddMessage("Dodge Start");
			
			if ( GetWitcherPlayer().GetHorseManager().IsItemEquippedByName( 'aardslow_tome' )
				&& !GetWitcherPlayer().IsItemEquippedByName( 'Navigator Compass' ) 
				&& !GetWitcherPlayer().IsItemEquippedByName( 'Navigator Compass Invisible' ) 
				&& thePlayer.GetBehaviorVariable(	'isRolling' ) >0 )
			{
				//theGame.witcherLog.AddMessage("<font size=\"40\">" + "Dodge Start   " + "</font>"  );
				PushState('Spell_New_Roll');
				return true;
			}
			
			check_special_dodges();
			
			if ( is_in_custom_anim )
			{
				//theGame.witcherLog.AddMessage("Dodge Start  is_in_custom_anim ");
				
				this.GotoState( 'Vigil_Dreaming' );
				thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT' );
				if( theInput.IsActionPressed( 'CbtRoll' ) )
				{
					this.AddTimer( 'spells_roll', 0.01f);
				}
				if( theInput.IsActionPressed( 'Dodge' ) )
				{
					this.AddTimer( 'spells_dodge', 0.01f);
				}
			}
		}
		if ( animEventType == AET_DurationEnd )
		{	
			RemoveTimer('tellDodgeEnd');
			performingDodge = false;
			//theGame.witcherLog.AddMessage("Dodge End ANIMEVENT");
			if ( isInSpecialDodge )
			{
				special_dodges_cancel();
			}
		}
	}
	timer function spells_roll( deltaTime : float , id : int)
	{
		if ( GetWitcherPlayer().GetHorseManager().IsItemEquippedByName( 'aardslow_tome' )
			&& !GetWitcherPlayer().IsItemEquippedByName( 'Navigator Compass' ) 
			&& !GetWitcherPlayer().IsItemEquippedByName( 'Navigator Compass Invisible' ) )
		{
			thePlayer.EvadePressed(EBAT_Roll);
			//PushState('Spell_New_Roll');
		}
		else
		{
			thePlayer.EvadePressed(EBAT_Roll);
		}
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + "Dodge Start   " + "</font>"  );
		//this.AddTimer( 'spells_rollnew', 0.0f);
	}
	timer function spells_dodge( deltaTime : float , id : int)
	{
		thePlayer.EvadePressed(EBAT_Dodge);
	}
	timer function tellDodgeEnd( deltaTime : float , id : int)
	{
		performingDodge = false;
	}
	
	
	event OnCastSpell( action : SInputAction )
	{
		var casthold : SInputAction;
		
		if ( IsPressed(action) )
		{
			if ( theGame.GetInteractionsManager().GetActiveInteraction() )
			{
				FactsSet( "spells_interaction_progress", 1, 1 );
			}
		}
		
		if ( IsPressed(action) && check_manual_aiming() && is_in_manual_aiming )
		{
			ManualAimingSwitch();
		}
		
		casthold = theInput.GetAction('CastMagicSpellHold');
		
		if ( IsReleased(action) && casthold.value < 0.7 && casthold.lastFrameValue < 0.7 )
		{
			if ( get_magic_item_quickslot() != 'empty' )
			{
				magic_item_quickslot_name = get_magic_item_quickslot();
			}
		
			if ( is_in_custom_anim /*&& state_name == 'SwordRingSpells'*/ && can_interrupt )
			{
				if ( GetWitcherPlayer().IsItemEquippedByName( magic_item_quickslot_name ) )
				{
					if ( Spells_get_spell_info( magic_item_quickslot_name, spell_name, signskill, alternate, act_signtype, alt, state_name ) )
					{
						if ( GetCurrentStateName() == 'Spell_New_Roll' )
						{
							cancel_new_roll();
							AddTimer( 'casssst', 0.01f);
						}
						else
						{
							thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT' );
							PushState('Vigil_Dreaming');
							GetMagicDreamer().PushState('Dreamer_Waiting');
							if ( GetMagicAddCombat().active )
							{
								GetMagicAddCombat().OnAttackInterrupt();
							}

							AddTimer( 'casssst', 0.01f);
						}
					}
				}
			}
			else
			if ( alternate )
			{
				PushState('Vigil_Dreaming');
			}
			else
			if ( spell_cast_allowed() )
			{
				process_magic_spells_quickslot();
				//theGame.witcherLog.AddMessage("original cast    "  );

			}
		}
	}
	timer function casssst( deltaTime : float , id : int)
	{
		if ( spell_cast_allowed() )
		{
			process_magic_spells_quickslot();
				//theGame.witcherLog.AddMessage("second cast    "  );
		}
	}
	
	
	event OnCastSpellsHold( action : SInputAction )
	{
		if ( IsPressed(action) )
		{
			
			if ( is_in_custom_anim /*&& state_name == 'SwordRingSpells'*/ && can_interrupt )
			{
				if ( Spells_get_spell_info_trophy( get_magic_item_trophy(), spell_name, signskill, alternate, act_signtype, alt, state_name ) )
				{
					if ( GetCurrentStateName() == 'Spell_New_Roll' )
					{
						cancel_new_roll();
						AddTimer( 'casssssssst', 0.01f);
					}
					else
					{
						thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT' );
						PushState('Vigil_Dreaming');
						if ( GetMagicAddCombat().active )
						{
							GetMagicAddCombat().OnAttackInterrupt();
						}
						AddTimer( 'casssssssst', 0.01f);
					}
				}
			}
			else
			if ( alternate )
			{
				PushState('Vigil_Dreaming');
			}
			else
			if ( spell_cast_allowed() )
			{
				process_magic_spells_trophy();
			}
		}
	}
	timer function casssssssst( deltaTime : float , id : int)
	{
		if ( spell_cast_allowed() )
		{
			process_magic_spells_trophy();
		}
	}

	event OnCastSpellAnimation( animEventName : name, animEventType : EAnimationEventType, animInfo : SAnimationEventAnimInfo )
	{
		var quen : W3QuenEntity;
		
	
		if ( animEventName == 'cast_end' || animEventName == 'cast_throw' )
		{
			quen = (W3QuenEntity)GetWitcherPlayer().GetSignEntity(ST_Quen);
			if(quen)
			{	
				clear_guarding_buffs_spells( true );	
			}
		}
	
	}
	
	event OnCastMagicSpellSpecial( action : SInputAction )
	{
		if ( IsPressed(action) )
		{
			if ( !GetBloodForm() && !theGame.GetInteractionsManager().GetActiveInteraction() &&
				( get_magic_item_trophy() == 'vampire_tome' 
				|| 
					( custom_book_has_spell( 'pure_existence' ) && GetWitcherPlayer().IsItemEquippedByName( 'safe_tome' ) ) ) )
			{
				if ( thePlayer.IsSwimming()	|| ( thePlayer.GetBehaviorVariable( 'inJumpState') == 1.0 && thePlayer.substateManager.m_SharedDataO.m_JumpTypeE != EJT_ToWater ) )
				{
					cast_blood_smoke();
				}
			}
			else if ( GetBloodForm() )
			{
				GetBloodForm().stop_existence();
			}
		}
	}
	
	function cast_blood_smoke()
	{
		var bloodmoon_form : BloodMoonForm;
		
		bloodmoon_form = (BloodMoonForm)theGame.CreateEntity( getQSSpawner().BloodMoonSpells.blood_moon_form, thePlayer.GetWorldPosition(), thePlayer.GetWorldRotation());
		bloodmoon_form.AddTag('blood_moon_smoke');
	}
	
	event OnDestroyed()
	{
	}

	timer function debug_slow_yrden( deltaTime : float , id : int)
	{
		var l_i 				: int;
		var yrdenEntities1 		:  array<W3YrdenEntity>;
		
		yrdenEntities1 = GetWitcherPlayer().yrdenEntities;
		
		for( l_i = 0 ; l_i < yrdenEntities1.Size() ; l_i += 1 )
		{
			if( yrdenEntities1[ l_i ].GetIsPlayerInside() )
			{
				if ( !slowdown_active )
				{
					theGame.SetTimeScale(0.6, theGame.GetTimescaleSource(7), theGame.GetTimescalePriority(7));
					theGame.RemoveTimeScale(theGame.GetTimescaleSource(7));
					theGame.SetTimeScale(0.6, theGame.GetTimescaleSource(7), theGame.GetTimescalePriority(7));
					
					slowdown_active = true;
				}
			}
			else
			{
				if ( slowdown_active )
				{
					theGame.RemoveTimeScale(theGame.GetTimescaleSource(7));
					slowdown_active = false;
				}
			}
		}
	}

	//timer function check_radial_menu( deltaTime : float , id : int)
	
	public function set_adrenaline_cast_spells( value : bool )
	{
		use_adrenaline_cast = value;
	}
	
	public function set_custom_book( value : bool )
	{
		filling_custom_spell_book = value;
	}
	
	public function set_custom_sign_type( value : ESignType )
	{
		custom_sigh_type = value;
	}
	
	public function set_can_interrupt( value : bool )
	{
		can_interrupt = value;
	}

	public function set_is_in_custom_anim_sword( value : bool )
	{
		is_in_custom_anim_sword = value;
	}

	public function set_is_in_custom_anim( value : bool )
	{
		is_in_custom_anim = value;
		if ( value )
		{
			//thePlayer.PushState('Vigil_watching_animation');
		}
		else
		{
			if ( thePlayer.GetCurrentStateName() == 'Vigil_watching_animation' )
			{
				//theGame.witcherLog.AddMessage("POP STATE");
				//thePlayer.PopState();
			}
		}
	}

	public function set_is_in_tel_spell( value : bool )
	{
		tel_spell_active = value;
	}

	public function set_casting_sword_spell( value : bool )
	{
		casting_sword_spell = value;
	}
	
	public function set_inside_energy( value : bool )
	{
		is_inside_energy = value;
	}
	
	public function set_inside_dancer_arena( value : bool )
	{
		is_inside_dancer_arena = value;
	}
	
	public function set_inside_veil( value : bool )
	{
		is_inside_veil = value;
	}
	
	public function set_storm( value : bool )
	{
		storm_is_active = value;
	}
	
	
	/*
	public function set_hit_received( value : bool )
	{
		hit_received = value;
	}
	
	*/
	public function set_magic_spellpower( value : float )
	{
		spellpower_final = value;
	}
	
	public function get_magic_spellpower() : float
	{
		return spellpower_final;
	}
	
	public function get_quickslot_item_names() : array<name>
	{
		return spell_item_names_quickslot;
	}
	
	public function get_trophy_item_names() : array<name>
	{
		return spell_item_names_trophy;
	}

	function closetooltip( optional temp : bool )		// NEXTGEN
	{
		if ( spelltooltip )
		{
			if ( !temp )									// NEXTGEN
			{
				spelltooltip = false;
			}
			
			overlayPopupRef = (CR4OverlayPopup)theGame.GetGuiManager().GetPopup('OverlayPopup');
			if ( overlayPopupRef )
			{
				overlayPopupRef.HideNotification();
			}
		}
	}
	function closeAdvtolltip( optional temp : bool )		// NEXTGEN
	{
		if ( spelladvtooltip )			
		{
			if ( !temp )										// NEXTGEN
			{
				spelladvtooltip = false;
			}
		
			if ( messageSpells )
			{
				messageSpells.CloseTutorialPopup();
				//Log("Spells: closeAdvtolltip");
			}
		}
	}
	function check_radial_menu()
	{
		var tempItem		: SItemUniqueId;		// NEXTGEN
		var tempName 		: name;				// NEXTGEN
	
		hud = (CR4ScriptedHud)theGame.GetHud();
		radialModule = (CR4HudModuleRadialMenu)hud.GetHudModule("RadialMenuModule");
		if ( radialModule.IsRadialMenuOpened() )
		{
			//if ( !rad_opened )
			//{
			//theGame.witcherLog.AddMessage("ShowRadialMenu");
			//}
			//rad_opened = true;
		}
		else 
		{
			if ( rad_opened )
			{
				rad_opened = false;
				
				closetooltip();
				
				closeAdvtolltip();
				
				if ( !Spells_OldGame() && !Spells_VladUi() )		// NEXTGEN
				{
					if ( !is_rad_menu_scroll_choosing_spells() )
					{
						if ( PREV_magic_item_quickslot_name != magic_item_quickslot_name )
						{
							magic_item_quickslot_name = PREV_magic_item_quickslot_name;
						}
					}
					else
					{
						GetWitcherPlayer().GetItemEquippedOnSlot( EES_Quickslot1, tempItem);
						tempName = thePlayer.GetInventory().GetItemName( tempItem );
						if ( tempName != magic_item_quickslot_name && spell_item_names_quickslot.Contains( thePlayer.GetInventory().GetItemName( lastSelectedSpellItem ) ) )
						{
							//magic_item_quickslot_name = thePlayer.GetInventory().GetItemName( tempItem );
							
							GetWitcherPlayer().EquipItem( lastSelectedSpellItem, EES_Quickslot1, false );
							//GetWitcherPlayer().SelectQuickslotItem( EES_Quickslot1 );
						}
						else
						{
							if ( PREV_magic_item_quickslot_name != magic_item_quickslot_name )
							{
								magic_item_quickslot_name = PREV_magic_item_quickslot_name;
							}
						}
					}
				}
			}
		}
	}
	event OnRadialTooltip( action : SInputAction )
	{
		var casthold : SInputAction;
		
		casthold = theInput.GetAction('SpellshudHold');
		
		if (  IsReleased(action) && casthold.value < 0.7 && casthold.lastFrameValue < 0.7 )
		{
			if ( !spelltooltip )
			{
				show_spell_tooltip( !Spells_OldGame() );		// NEXTGEN
				spelltooltip = true;
			}
			else
			{
				closetooltip();
			}
		}
	}
	event OnRadialTooltipAdv( action : SInputAction )
	{
		if ( IsPressed(action) )
		{
			if ( !spelladvtooltip )				// NEXTGEN
			{
				//closetooltip();
				show_spell_advanced_tooltip( chosenString == "QuickSlot" && !Spells_OldGame() );	// NEXTGEN
				spelladvtooltip = true;
			}
			else
			{
				closeAdvtolltip();
				spelladvtooltip = false;
			}
		}
	}
	
	
	public function spells_show_radial_menu()
	{
		rad_opened = true;
		PREV_magic_item_quickslot_name = magic_item_quickslot_name;		// NEXTGEN
	}
	
	public function spells_OnActivateSlot( slotName : string, optional swappingItems : bool, optional lastSelectedItem : SItemUniqueId, optional isTabOrBumper : bool )	// NEXTGEN
	{
		Log("Spells: OnActivateSlot, swappingItems = " + swappingItems + ", isTabOrBumper = " + isTabOrBumper );
		
		if ( !Spells_OldGame() && !Spells_VladUi() )			// NEXTGEN
		{
			if ( slotName == "slot3" )
			{
				if ( spell_item_names_quickslot.Contains( thePlayer.GetInventory().GetItemName( lastSelectedItem ) ) )
				{
					lastSelectedSpellItem = lastSelectedItem;
				
					magic_item_quickslot_name = thePlayer.GetInventory().GetItemName( lastSelectedItem );
				
					if ( rad_opened && swappingItems )
					{
						if ( spelltooltip )
						{
							show_spell_tooltip( true );
						}
						
						if ( spelladvtooltip )
						{
							show_spell_advanced_tooltip( true, true );
						}
					}
				}
				else
				{
					lastSelectedSpellItem = GetInvalidUniqueId();
				
					closetooltip( true );
					closeAdvtolltip( true );
				}
				//theGame.GetGuiManager().ShowNotification( "slot3, " + magic_item_quickslot_name, 2000 );
			}
		}
	}
	
	public function spells_radial_menu_slot( chosen : string )
	{
		var item		 	: SItemUniqueId;
		var prevname		: name;
		var prevsign		: string;
		
		//theGame.GetGuiManager().ShowNotification("Spells: Slot = " + chosen, 3000 );
		
		prevname = magic_item_quickslot_name;
		prevsign = chosenString;
		
		slot_name = StrLower( chosen );
		if ( slot_name == slot1 )
		{
			GetWitcherPlayer().GetItemEquippedOnSlot( EES_Quickslot1, item );
			if ( spell_item_names_quickslot.Contains( thePlayer.GetInventory().GetItemName( item ) ) )
			{
				magic_item_quickslot_name = thePlayer.GetInventory().GetItemName( item );
			}
		}
		if ( Spells_OldGame() || Spells_VladUi() )			// NEXTGEN
		{
			if ( slot_name == slot2 )
			{
				GetWitcherPlayer().GetItemEquippedOnSlot( EES_Quickslot2, item );
				if ( spell_item_names_quickslot.Contains( thePlayer.GetInventory().GetItemName( item ) ) )
				{
					magic_item_quickslot_name = thePlayer.GetInventory().GetItemName( item );
				}
			}
		}
		if ( prevname != magic_item_quickslot_name && spelltooltip ) 
		{
			show_spell_tooltip();
		}
		
		if ( chosen == "Aard"  )  { chosenString = "Aard";  }
		else if ( chosen == "Axii"  )  { chosenString = "Axii";  }
		else if ( chosen == "Quen"  )  { chosenString = "Quen";  }
		else if ( chosen == "Igni"  )  { chosenString = "Igni";  }
		else if ( chosen == "Yrden" )  { chosenString = "Yrden"; }
		else if ( StrLower( chosen ) == slot1 || ( StrLower( chosen ) == slot2 && ( Spells_OldGame() || Spells_VladUi() ) ) )  { chosenString = "QuickSlot"; }			// NEXTGEN
		else { chosenString = "none"; }
		
		if ( prevsign != chosenString && messageSpells )
		{
			show_spell_advanced_tooltip( chosenString == "QuickSlot", is_rad_menu_scroll_choosing_spells() );	// NEXTGEN
		}
		
		//GetMagicSpellsSpawner().AddTimer('itemEquipping', 0.1 );
		//theGame.GetGuiManager().ShowNotification( chosen, 9000000 );
	}	
	
	public function get_signskill_spells() : ESkill
	{
		return signskill;
	}
	
	public function damage_taken( attacker : CActor, dmgact : W3DamageAction )
	{
		actor_attacker = attacker;
		RemoveTimer( 'delayedResetReaction' );
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + thePlayer.GetBehaviorVariable( 'HitReactionType' ) + "</font>"  );
		AddTimer( 'delayedHitReaction', 0.01 );
		AddTimer( 'delayedResetReaction', 2 );
	
	}
	timer function delayedHitReaction( deltaTime : float , id : int)
	{
		if ( thePlayer.GetBehaviorVariable( 'HitReactionType' ) == 0 )
		{
			return;
		}
		spellsHRT = thePlayer.GetBehaviorVariable( 'HitReactionType' );
		//theGame.witcherLog.AddMessage("<font size=\"40\">" + thePlayer.GetBehaviorVariable( 'HitReactionType' ) + "</font>"  );
	
		if ( is_in_manual_aiming )
		{
			clean_manual_aiming();
		}
		
		PushState( 'Vigil_Nightmare' );
		GetMagicDreamer().PushState('Dreamer_Waiting');
		
		if ( GetMagicAddCombat().active )
		{
			GetMagicAddCombat().OnAttackInterruptHit();
		}
		
		if ( SPGetSpiritualBlade().active )
		{
			SPGetSpiritualBlade().OnAttackHit();
		}
		
		if ( GetArdatBow().beh_attached )
		{
			GetArdatBow().OnDeinit_ardat_aiming( true );
		}
		
	}
	timer function delayedResetReaction( deltaTime : float , id : int)
	{
		thePlayer.SetBehaviorVariable( 'HitReactionType', 0 );
	}

	function process_magic_spells_quickslot()
	{
		signtype = GetWitcherPlayer().GetEquippedSign();
		
		if ( get_magic_item_quickslot() != 'empty' )
		{
			magic_item_quickslot_name = get_magic_item_quickslot();
		}
		
		if ( GetWitcherPlayer().IsItemEquippedByName( magic_item_quickslot_name ) )
		{
			if ( Spells_get_spell_info( magic_item_quickslot_name, spell_name, signskill, alternate, act_signtype, alt, state_name ) )
			{
				signtype = GetWitcherPlayer().GetEquippedSign();
				//spellpower_final = get_spellpower_spells( false, signskill );
				spellpower_final = get_spellpower_spells_signs();
				//theGame.witcherLog.AddMessage("Sign SKILL  " + (string)signskill );
				//theGame.witcherLog.AddMessage("Spellpower Final  " + spellpower_final );
				this.GotoState( 'Vigil_Casting' );
			}
		}
	}

	function process_magic_spells_trophy()
	{
	
		if ( get_magic_item_quickslot() != 'empty' )
		{
			magic_item_quickslot_name = get_magic_item_quickslot();
		}
		
		if ( Spells_get_spell_info_trophy( get_magic_item_trophy(), spell_name, signskill, alternate, act_signtype, alt, state_name ) )
		{
			signtype = GetWitcherPlayer().GetEquippedSign();
			//spellpower_final = get_spellpower_spells( false, signskill );
			spellpower_final = get_spellpower_spells_signs();
			//theGame.witcherLog.AddMessage("Sign SKILL  " + (string)signskill );
			//theGame.witcherLog.AddMessage("Spellpower Final  " + spellpower_final );
			this.GotoState( 'Vigil_Casting' );
		}
	}


	public function IsAlt() : Bool
	{
		return alternate;
	}
	
	public function Spells_get_hand_pos() : Vector
	{
		return hand_aim_position;
	}
	
	public function Spells_get_hand_aim() : Vector
	{
		return hand_aim_direction;
	}
	
	timer function spells_enable_bloom( deltaTime : float , id : int)
	{
		if ( thePlayer.GetBehaviorVariable	( 'IsCastingSign' ) != 1 )
		{
			bloom_disabled = false;
			theGame.GetInGameConfigWrapper().SetVarValue('PostProcess', 'AllowBloom', "true" );
		}
	}
	
	timer function rotate_towards_target( deltaTime : float , id : int)
	{
		var movementAdjustor 														: CMovementAdjustor;
		var ticket_spell	 														: SMovementAdjustmentRequestTicket;	
		
		movementAdjustor = thePlayer.GetMovingAgentComponent().GetMovementAdjustor();
		ticket_spell = movementAdjustor.CreateNewRequest( 'Spells_rotation');
		movementAdjustor.MaxRotationAdjustmentSpeed( ticket_spell, 500 );
		movementAdjustor.MaxLocationAdjustmentSpeed( ticket_spell, 500 );
		movementAdjustor.RotateTowards( ticket_spell, actor );
	}
	
	timer function rotate_towards_camera( deltaTime : float , id : int)
	{
		var movementAdjustor 														: CMovementAdjustor;
		var ticket_spell	 														: SMovementAdjustmentRequestTicket;	
		
		movementAdjustor = thePlayer.GetMovingAgentComponent().GetMovementAdjustor();
		ticket_spell = movementAdjustor.CreateNewRequest( 'Spells_rotation');
		movementAdjustor.MaxRotationAdjustmentSpeed( ticket_spell, 500 );
		movementAdjustor.MaxLocationAdjustmentSpeed( ticket_spell, 500 );
		movementAdjustor.RotateTo( ticket_spell, VecHeading( theCamera.GetCameraDirection() ) );
	}
	
	timer function destroy_summoned_stone_golem( deltaTime : float , id : int)
	{
		destroy_stone_golems();
	}
	function destroy_stone_golems()
	{
		var ents_destroy									: array< CEntity >;
		var acts_destroy									: array< CActor >;
		var i 												: int;
		var portal											: CEntity;
		var pos 											: Vector;
		
		//theGame.witcherLog.AddMessage("destroy_summoned_stone_golem");
		theGame.GetEntitiesByTag('spells_stone_golem', ents_destroy );
		for( i=0; i<ents_destroy.Size(); i+=1 )
		{
			pos = ents_destroy[i].GetWorldPosition();
			pos.Z += 1;
			portal = theGame.CreateEntity( getQSSpawner().CommonSpells.portal_for_golems, pos );
			portal.PlayEffect('teleport');
			portal.StopAllEffects();
			portal.DestroyAfter( 1 );
			ents_destroy[i].Destroy();
		} 	
		RemoveTimer( 'evaluate_targets_for_stone_golem' );
	}
	timer function evaluate_targets_for_stone_golem( deltaTime : float , id : int)
	{
		var actors											: array< CActor >;
		var golem 											: CNewNPC;
		var i 												: int;
		
		golem = theGame.GetNPCByTag('spells_stone_golem_npc');
		actors = golem.GetNPCsAndPlayersInRange( 20, 100, , FLAG_OnlyAliveActors );
		for( i = 0; i < actors.Size(); i += 1 )
		{
			if ( spells_checkAttitude( actors[i] ) )
			{ 
				actors[i].SetAttitude( golem, AIA_Hostile ); 
				golem.SetAttitude( actors[i], AIA_Hostile ); 
			}
			else
			{ 
				golem.SetAttitude( actors[i], AIA_Friendly ); 
			}
		}
	}
	
	
	timer function destroy_summoned_ice_golem( deltaTime : float , id : int)
	{
		destroy_ice_golems();
	}
	function destroy_ice_golems()
	{
		var ents_destroy									: array< CEntity >;
		var acts_destroy									: array< CActor >;
		var i 												: int;
		var portal											: CEntity;
		var pos 											: Vector;
		
		//theGame.witcherLog.AddMessage("destroy_summoned_ice_golem");
		theGame.GetEntitiesByTag('spells_ice_golem', ents_destroy );
		for( i=0; i<ents_destroy.Size(); i+=1 )
		{
			pos = ents_destroy[i].GetWorldPosition();
			pos.Z += 1;
			portal = theGame.CreateEntity( getQSSpawner().CommonSpells.portal_for_golems, pos );
			portal.PlayEffect('teleport');
			portal.StopAllEffects();
			portal.DestroyAfter( 1 );
			ents_destroy[i].Destroy();
		} 	
		RemoveTimer( 'evaluate_targets_for_ice_golem' );
	}
	timer function evaluate_targets_for_ice_golem( deltaTime : float , id : int)
	{
		var actors											: array< CActor >;
		var golem 											: CNewNPC;
		var i 												: int;
		
		golem = theGame.GetNPCByTag('spells_ice_golem_npc');
		actors = golem.GetNPCsAndPlayersInRange( 20, 100, , FLAG_OnlyAliveActors );
		for( i = 0; i < actors.Size(); i += 1 )
		{
			if (spells_checkAttitude( actors[i] ) )
			{ 
				actors[i].SetAttitude( golem, AIA_Hostile ); 
				golem.SetAttitude( actors[i], AIA_Hostile ); 
			}
			else
			{ 
				golem.SetAttitude( actors[i], AIA_Friendly ); 
			}
		}
	}
	
	timer function destroy_summoned_fire_golem( deltaTime : float , id : int)
	{
		destroy_fire_golems();
	}
	function destroy_fire_golems()
	{
		var ents_destroy									: array< CEntity >;
		var acts_destroy									: array< CActor >;
		var i 												: int;
		var portal											: CEntity;
		var pos 											: Vector;
		
		//theGame.witcherLog.AddMessage("destroy_summoned_fire_golem");
		theGame.GetEntitiesByTag('spells_fire_golem', ents_destroy );
		for( i=0; i<ents_destroy.Size(); i+=1 )
		{
			pos = ents_destroy[i].GetWorldPosition();
			pos.Z += 1;
			portal = theGame.CreateEntity( getQSSpawner().CommonSpells.portal_for_golems, pos );
			portal.PlayEffect('teleport');
			portal.StopAllEffects();
			portal.DestroyAfter( 1 );
			ents_destroy[i].Destroy();
		} 	
		RemoveTimer( 'evaluate_targets_for_fire_golem' );
	}
	timer function evaluate_targets_for_fire_golem( deltaTime : float , id : int)
	{
		var actors											: array< CActor >;
		var golem 											: CNewNPC;
		var i 												: int;
		
		golem = theGame.GetNPCByTag('spells_fire_golem_npc');
		actors = golem.GetNPCsAndPlayersInRange( 20, 100, , FLAG_OnlyAliveActors );
		for( i = 0; i < actors.Size(); i += 1 )
		{
			if ( spells_checkAttitude( actors[i] ) )
			{ 
				actors[i].SetAttitude( golem, AIA_Hostile ); 
				golem.SetAttitude( actors[i], AIA_Hostile ); 
			}
			else
			{ 
				golem.SetAttitude( actors[i], AIA_Friendly ); 
			}
		}
	}
	
	timer function destroy_summoned_panther( deltaTime : float , id : int)
	{
		destroy_panthers();
	}
	function destroy_panthers()
	{
		var ents_destroy									: array< CEntity >;
		var acts_destroy									: array< CActor >;
		var i 												: int;
		var portal											: CEntity;
		var pos 											: Vector;
		
		//theGame.witcherLog.AddMessage("destroy_summoned_fire_golem");
		theGame.GetEntitiesByTag('spells_panther', ents_destroy );
		for( i=0; i<ents_destroy.Size(); i+=1 )
		{
			pos = ents_destroy[i].GetWorldPosition();
			pos.Z += 0.5;
			portal = theGame.CreateEntity( getQSSpawner().CommonSpells.portal_for_golems, pos );
			portal.PlayEffect('teleport');
			portal.StopAllEffects();
			portal.DestroyAfter( 1 );
			ents_destroy[i].Destroy();
		} 	
		RemoveTimer( 'evaluate_targets_for_panther' );
	}
	timer function evaluate_targets_for_panther( deltaTime : float , id : int)
	{
		var actors											: array< CActor >;
		var golem 											: CNewNPC;
		var i 												: int;
		
		golem = theGame.GetNPCByTag('spells_panther_npc');
		actors = golem.GetNPCsAndPlayersInRange( 20, 100, , FLAG_OnlyAliveActors );
		for( i = 0; i < actors.Size(); i += 1 )
		{
			if ( spells_checkAttitude( actors[i] ) )
			{ 
				actors[i].SetAttitude( golem, AIA_Hostile ); 
				golem.SetAttitude( actors[i], AIA_Hostile ); 
			}
			else
			{ 
				golem.SetAttitude( actors[i], AIA_Friendly ); 
			}
		}
	}
	
	function create_sword_standard_effects()
	{
		var templatename2 	: string;
		var n 					: float;
		var lenght				: float;
		var rotation			: EulerAngles;
		var to_destroy			: array< CEntity >;
		var to_destroy2		: array< CEntity >;
		var effects			: array< CEntity >;
		var i					: int;
		var euler_sword		: EulerAngles;
		var swordeffect		: CEntity;

		if ( theGame.GetEntityByTag('spells_veil_sword') && is_holding_sword_spells() && !thePlayer.GetWeaponHolster().IsOnTheMiddleOfHolstering() )
		{
			if ( is_inside_energy )
			{
				theGame.GetEntityByTag('spells_veil_sword').StopAllEffects();
			}
			else if ( is_inside_veil 
					&& !theGame.GetInGameConfigWrapper().GetVarValue('magic_spells_main', 'disable_effects_on_sword') 
					&& !dodge_lock 
					&& !GetMagicAddCombat().active
					&& !SPGetSpiritualBlade().active
					)
			{
				theGame.GetEntityByTag('spells_veil_sword').PlayEffectSingle('sword_veil');
			}
			else
			{
				theGame.GetEntityByTag('spells_veil_sword').StopAllEffects();
			}
			
			if ( dodge_lock )
			{
				theGame.GetEntityByTag('spells_veil_sword').StopAllEffects();
				theGame.GetEntityByTag('spells_veil_sword').DestroyEffect('sword_veil');
			}
		}
		else
		{
			theGame.GetEntityByTag('spells_veil_sword').StopAllEffects();
		}
	}
	
	var disableSwords			: bool;
	var to_destroy				: array< CEntity >;
	var euler_sword			: EulerAngles;
	var swordeffect			: CEntity;
	var currentsign_sword		: ESignType;
	var currentsign_xbow		: ESignType;
	var holdsSwords			: bool;
	var checkBolts				: bool;
	var checkEnableXbow		: bool;
	var xboweffect_active		: bool;
	var xbow_hand_effect		: name;
	function watchingLukatiel()
	{
		var swordeffect_active	: bool;
	
		if ( !lukatielSpawner )
		{
			if ( getQSSpawner().SwordRingSpells.fin )
			{
				lukatielSpawner = true;
				
				//theGame.GetGuiManager().ShowNotification( "spawnerReady", 3000 );
			}
			else
			{
				return;
			}
		}
	
		holdsSwords 	= is_holding_sword_spells();
		disableSwords 	= theGame.GetInGameConfigWrapper().GetVarValue('magic_spells_main', 'disable_effects_on_sword');
	
		if ( FactsQuerySum( "vigil_addCombat_blades_activated" ) > 0 || FactsQuerySum( "vigil_addCombat_blades_deactivated" ) > 0 )
		{
			swordeffect_active = false;
			
			theGame.GetEntitiesByTag('lukatiel_sword_trails', to_destroy );
			for( i=0; i<to_destroy.Size(); i+=1 )
			{
				to_destroy[i].Destroy();
			}
			theGame.GetEntitiesByTag('lukatiel_sword_trails2', to_destroy );
			for( i=0; i<to_destroy.Size(); i+=1 )
			{
				to_destroy[i].Destroy();
			}
			
			theGame.GetEntitiesByTag('sword_ring_standard_effects', to_destroy );
			for( i=0; i<to_destroy.Size(); i+=1 )
			{
				to_destroy[i].Destroy();
			}
			RemoveTimer('lukatiel_aard_add');
			
			theGame.GetEntitiesByTag('sp_add_sword_trails', to_destroy );
			for( i=0; i<to_destroy.Size(); i+=1 )
			{
				to_destroy[i].Destroy();
			}
			
			FactsRemove( "vigil_addCombat_blades_activated" );
			FactsRemove( "vigil_addCombat_blades_deactivated" );
		}
		
		if( holdsSwords
				&& !is_inside_energy 
				&& !thePlayer.GetWeaponHolster().IsOnTheMiddleOfHolstering() 
				&& !disableSwords
				&& !is_inside_veil
				) 
		{
			if ( !theGame.GetEntityByTag( 'sword_ring_standard_effects' ) )
			{
				if ( GetMagicAddCombat().active && GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Blades' )
				{
					swordeffect = (CEntity)theGame.CreateEntity( getQSSpawner().SwordRingSpells.sword_standard_effects, thePlayer.GetWorldPosition() );
					swordeffect.CreateAttachment( GetMagicAddCombat().r_blade, 'trail' );
					swordeffect.AddTag('sword_ring_standard_effects');
					swordeffect.AddTag('sword_ring_standard_effects_default');
					
					swordeffect = (CEntity)theGame.CreateEntity( getQSSpawner().SwordRingSpells.sword_standard_effects, thePlayer.GetWorldPosition() );
					swordeffect.CreateAttachment( GetMagicAddCombat().l_bladeA, 'trail' );
					swordeffect.AddTag('sword_ring_standard_effects');
					swordeffect.AddTag('sword_ring_standard_effects_default2');
					
				}
				else
				if ( GetMagicAddCombat().active && GetMagicAddCombat().GetCurrentStateName() == 'Magic_AdditionalCombat_Spear' )
				{
					swordeffect = (CEntity)theGame.CreateEntity( getQSSpawner().SwordRingSpells.sword_standard_effects, thePlayer.GetWorldPosition() );
					swordeffect.CreateAttachment( GetMagicAddCombat().theta_weapon, , Vector( 0, 0, 0.0 ) );
					swordeffect.AddTag('sword_ring_standard_effects');
					swordeffect.AddTag('sword_ring_standard_effects_default');
					
					swordeffect = (CEntity)theGame.CreateEntity( getQSSpawner().SwordRingSpells.sword_standard_effects, thePlayer.GetWorldPosition() );
					swordeffect.CreateAttachment( GetMagicAddCombat().theta_weapon, , Vector( 0, 0, 0.5 ) );
					swordeffect.AddTag('sword_ring_standard_effects');
					swordeffect.AddTag('sword_ring_standard_effects_default2');
					
				}
				else if ( SPGetSpiritualBlade().active )
				{
					euler_sword.Roll = -11; euler_sword.Pitch = 0; euler_sword.Yaw = 0; 
					swordeffect = (CEntity)theGame.CreateEntity( getQSSpawner().SwordRingSpells.sword_standard_effects, thePlayer.GetWorldPosition() );
					//swordeffect.CreateAttachment( thePlayer, 'r_weapon' , Vector( -0.07, 0, 0.75 ), euler_sword );
					swordeffect.CreateAttachment( SPGetSpiritualBlade(),  , Vector( -0.05, 0, 0.9 ), euler_sword );
					swordeffect.AddTag('sword_ring_standard_effects');
					swordeffect.AddTag('sword_ring_standard_effects_default');
				}
				else
				{
					swordeffect = (CEntity)theGame.CreateEntity( getQSSpawner().SwordRingSpells.sword_standard_effects, thePlayer.GetWorldPosition() );
					swordeffect.CreateAttachment( thePlayer, 'r_weapon' , Vector( 0, 0, 0.5 ) );
					swordeffect.AddTag('sword_ring_standard_effects');
					swordeffect.AddTag('sword_ring_standard_effects_default');
					
				}
			}
			
			if ( swordeffect_active && dodge_lock )
			{
				swordeffect_active = false;
				
				theGame.GetEntitiesByTag('lukatiel_sword_trails', to_destroy );
				for( i=0; i<to_destroy.Size(); i+=1 )
				{
					to_destroy[i].StopAllEffects();
				}
				theGame.GetEntitiesByTag('lukatiel_sword_trails2', to_destroy );
				for( i=0; i<to_destroy.Size(); i+=1 )
				{
					to_destroy[i].StopAllEffects();
				}
				
				theGame.GetEntitiesByTag('sword_ring_standard_effects', to_destroy );
				for( i=0; i<to_destroy.Size(); i+=1 )
				{
					to_destroy[i].DestroyAllEffects();
				}
				RemoveTimer('lukatiel_aard_add');
			}
		
			if ( currentsign_sword != GetWitcherPlayer().GetEquippedSign() )
			{
				swordeffect_active = false;
				
				theGame.GetEntitiesByTag('sword_ring_standard_effects', to_destroy );
				for( i=0; i<to_destroy.Size(); i+=1 )
				{
					to_destroy[i].StopAllEffects();
				}
				RemoveTimer('lukatiel_aard_add');
			}
			currentsign_sword = GetWitcherPlayer().GetEquippedSign();
			
			if ( !swordeffect_active && !dodge_lock )
			{
				switch( currentsign_sword )
				{
					case ST_Igni:
						{
							thePlayer.SoundEvent("fx_rune_activate_igni");
							theGame.GetEntityByTag( 'sword_ring_standard_effects_default' ).PlayEffectSingle('igni');
							theGame.GetEntityByTag( 'sword_ring_standard_effects_default2' ).PlayEffectSingle('igni');
							swordeffect_active = true;
						}
						break;
				
					case ST_Axii:
						{
							thePlayer.SoundEvent("fx_rune_activate_igni");
							theGame.GetEntityByTag( 'sword_ring_standard_effects_default' ).PlayEffectSingle('axii');
							theGame.GetEntityByTag( 'sword_ring_standard_effects_default2' ).PlayEffectSingle('axii');
							swordeffect_active = true;
						}
						break;
					
					case ST_Aard:
						{
							thePlayer.SoundEvent("fx_rune_activate_aard");
							theGame.GetEntityByTag( 'sword_ring_standard_effects_default' ).PlayEffectSingle('aard');
							theGame.GetEntityByTag( 'sword_ring_standard_effects_default2' ).PlayEffectSingle('aard');
							swordeffect_active = true;
							
							AddTimer('lukatiel_aard_add', 0.1 , true );
						}
						break;
					
					case ST_Quen:
						{
							thePlayer.SoundEvent("fx_rune_activate_igni");
							theGame.GetEntityByTag( 'sword_ring_standard_effects_default' ).PlayEffectSingle('quen');
							theGame.GetEntityByTag( 'sword_ring_standard_effects_default2' ).PlayEffectSingle('quen');
							swordeffect_active = true;
						}
						break;
					
					case ST_Yrden:
						{
							thePlayer.SoundEvent("fx_rune_activate_yrden");
							theGame.GetEntityByTag( 'sword_ring_standard_effects_default' ).PlayEffectSingle('yrden');
							theGame.GetEntityByTag( 'sword_ring_standard_effects_default2' ).PlayEffectSingle('yrden');
							theGame.GetEntityByTag( 'sword_ring_standard_effects_default' ).PlayEffectSingle('yrden_electricity');
							theGame.GetEntityByTag( 'sword_ring_standard_effects_default2' ).PlayEffectSingle('yrden_electricity');
							
							swordeffect_active = true;
						}
						break;
						
					default:		
						break;
				}
			}
		}
		else
		{
			destroySwordFX();
			swordeffect_active = false;
		}
		checkBolts 		= check_bolts_spells( true );
		checkEnableXbow	= theGame.GetInGameConfigWrapper().GetVarValue('magic_spells_main', 'enable_crossbow_effects');
		if ( checkBolts && checkEnableXbow )
		{
			if ( currentsign_xbow != GetWitcherPlayer().GetEquippedSign() )
			{
				xboweffect_active = false;
				GetMagicEffectLeft().StopEffect( xbow_hand_effect );
			}
			currentsign_xbow = GetWitcherPlayer().GetEquippedSign();
			
			if ( !xboweffect_active )
			{
				switch( currentsign_xbow )
				{
					case ST_Igni:
						{
							xbow_hand_effect = 'igni';
						}
						break;
				
					case ST_Axii:
						{
							xbow_hand_effect = 'axii';
						}
						break;
					
					case ST_Aard:
						{
							xbow_hand_effect = 'aard';
						}
						break;
					
					case ST_Quen:
						{
							xbow_hand_effect = 'quen';
						}
						break;
					
					case ST_Yrden:
						{
							xbow_hand_effect = 'yrden';
						}
						break;
						
					default:		
						break;
				}
				
				GetMagicEffectLeft().PlayEffect( xbow_hand_effect );
				xboweffect_active = true;
			}
		}
		else
		{
			destroyXbowFX();
			xboweffect_active = false;
		}
	
	}
	function destroyXbowFX()
	{
		GetMagicEffectLeft().StopEffect( xbow_hand_effect );
	}
	function destroySwordFX()
	{
		theGame.GetEntitiesByTag('lukatiel_sword_trails', to_destroy );
		for( i=0; i<to_destroy.Size(); i+=1 )
		{
			to_destroy[i].RemoveTag( 'lukatiel_sword_trails' );
			to_destroy[i].StopAllEffects();
			to_destroy[i].DestroyAfter(5);
		}
		theGame.GetEntitiesByTag('lukatiel_sword_trails2', to_destroy );
		for( i=0; i<to_destroy.Size(); i+=1 )
		{
			to_destroy[i].RemoveTag( 'lukatiel_sword_trails2' );
			to_destroy[i].StopAllEffects();
			to_destroy[i].DestroyAfter(5);
		}
		theGame.GetEntitiesByTag('sword_ring_standard_effects', to_destroy );
		for( i=0; i<to_destroy.Size(); i+=1 )
		{
			to_destroy[i].RemoveTag( 'sword_ring_standard_effects' );
			to_destroy[i].RemoveTag( 'sword_ring_standard_effects_default' );
			to_destroy[i].StopAllEffects();
			to_destroy[i].DestroyAfter(5);
			to_destroy[i].BreakAttachment();
		}
		RemoveTimer('lukatiel_aard_add');
	}
	
	timer function lukatiel_aard_add( deltaTime : float , id : int)
	{
		theGame.GetEntityByTag( 'sword_ring_standard_effects_default' ).PlayEffect('aard_add');
		theGame.GetEntityByTag( 'sword_ring_standard_effects_default2' ).PlayEffect('aard_add');
	}
	
	function check_manual_aiming()	: bool
	{
		manual_aiming_active = false;
		
		if ( get_magic_item_quickslot() != 'empty' )
		{
			if ( !manual_aiming_active )
			{
				manual_aiming_active = true;
			}
		}
		else
		{
			if ( manual_aiming_active )
			{
				manual_aiming_active = false;
			}
		}
		
		return manual_aiming_active;
	}
	
	timer function manualAimingKeyPressed( deltaTime : float , id : int)
	{
		var size : int;
		
		manual_aim_spells.Clear();
		check_ma_spells();
		size = manual_aim_spells.Size();
		
		if ( theInput.IsActionPressed( 'SpellsManual' ) && check_manual_aiming() && !is_in_manual_aiming && spell_manual_aiming_allowed() && size >0 && !ulacileTransfer )
		{
			if ( GetWitcherPlayer().OnRaiseSignEvent() )
			{
				/*
				if ( ulacileTransfer )
				{
					thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT' );
				}
				*/
				
				thePlayer.BlockAction(EIAB_Parry,'spells_aiming');
			
				is_in_manual_aiming = true;
			
				act_signtype = ST_Igni;
			
				thePlayer.SetBehaviorVariable	( 'alternateSignCast', 1 );
				thePlayer.SetBehaviorVariable	( 'SignNum', (int)ST_Igni );
				thePlayer.SetBehaviorVariable	( 'IsCastingSign', 1 );
				
				thePlayer.playerAiming.StartAiming( spells_em_bolt() );
				thePlayer.PushState( 'camera_hack' ); 
				
				prevcontextspells = theInput.GetContext();
				theInput.SetContext( 'ThrowHoldSpellsss' );
				
				if ( manual_aim_queue >= size )
				{
					manual_aim_queue = 0;
				}
				manual_aim_spell = manual_aim_spells[manual_aim_queue];
				
				create_ma_hand_effects();
				
				//theGame.witcherLog.AddMessage("START MANUAL");
			}
		}
	}
	
	event OnStartManualAiming( action : SInputAction )
	{
		if ( IsPressed(action) )
		{
			AddTimer( 'manualAimingKeyPressed', 0.2 );
		}
		
		if ( IsReleased(action) )
		{
			RemoveTimer( 'manualAimingKeyPressed' );
			
			if ( !is_in_manual_aiming )
			{
				if ( GetMagicAddCombat().active && check_manual_aiming() )
				{
					GetMagicAddCombat().OnManualAimKeyPressedAndReleased();
				}
				if ( SPGetSpiritualBlade().active && check_manual_aiming() )
				{
					SPGetSpiritualBlade().OnManualAimKeyPressedAndReleased();
				}
			}
			else
			{
				clean_manual_aiming();
			}
		}
	}
	
	function ManualAimingSwitch()
	{	
		var size 			: int;
		var prevspell		: name;
	
		prevspell = manual_aim_spell;
	
		size = manual_aim_spells.Size();
		manual_aim_queue += 1;
		if ( manual_aim_queue >= size )
		{
			manual_aim_queue = 0;
		}
		
		manual_aim_spell = manual_aim_spells[manual_aim_queue];
		
		if ( prevspell != manual_aim_spell )
		{
			create_ma_hand_effects();
		}
		
		if ( manual_aim_spell != 'valerie_stream' )
		{
			if ( BloodMoonValerieStream )
			{
				BloodMoonValerieStream( false );
			}
		}
	}
	
	event OnShootManualAiming( action : SInputAction )
	{
		if ( IsPressed(action) && check_manual_aiming() && is_in_manual_aiming )
		{	
			//theGame.witcherLog.AddMessage("SPELL  =  " + manual_aim_spell );
			shoot_ma_hand_spells();
		}
	}
	
	function add_ma_spell( spell : name )
	{	
		manual_aim_spells.PushBack(spell);
	}
	
	function clean_manual_aiming()
	{	
		is_in_manual_aiming = false;
		thePlayer.PopState();   
		
		thePlayer.SetBehaviorVariable( 'alternateSignCast', 0 );
		thePlayer.SetBehaviorVariable( 'IsCastingSign', 0 );
		
		theInput.SetContext( prevcontextspells );
		
		GetMagicAimSpells().StopAllEffects();
		GetMagicAimSpells().DestroyAfter(3);
		GetMagicAimSpells().RemoveTag('magic_spell_aim_effect');
		
		GetMagicShootSpells().StopAllEffects();
		GetMagicShootSpells().DestroyAfter(3);
		GetMagicShootSpells().RemoveTag('magic_spell_shoot_effect');
		
		AddTimer( 'unblock_parry_hack', 0.2 );
		//theGame.witcherLog.AddMessage("END MANUAL");
		////
		
			theGame.GetEntityByTag( 'spells_stream_collision' ).StopAllEffects();
			theGame.GetEntityByTag( 'spells_stream_collision' ).DestroyAfter(3);
			theGame.GetEntityByTag( 'spells_stream_collision' ).RemoveTag( 'spells_stream_collision' );
			
			GetMagicEffectLeft().SoundEvent("monster_dettlaff_monster_combat_trap_trapped_LP_stop");
		////
		
		//Log("Spells: BloodMoonValerieStream = " + BloodMoonValerieStream );
		if ( BloodMoonValerieStream )
		{
			BloodMoonValerieStream( false );
		}
		//Log("Spells: BloodMoonValerieStream = " + BloodMoonValerieStream );
	}
	timer function unblock_parry_hack( deltaTime : float , id : int)
	{
		thePlayer.UnblockAction(EIAB_Parry,'spells_aiming');
	}
	
	function drinkhealth( val : float )
	{	
		drink_health_val = val;
		drink_health_val_act = drink_health_val * 0.04;
		AddTimer('drink_health_proc', 0.1, true );
	}
	timer function drink_health_proc( deltaTime : float , id : int)
	{
		if ( drink_health_val >0 )
		{
			GetWitcherPlayer().GainStat( BCS_Vitality, drink_health_val_act );
			drink_health_val -= drink_health_val_act;
		}
		else
		{
			RemoveTimer('drink_health_proc');
		}
	}
	
	var dodgeAssassinTemp		: CEntityTemplate;
	var dodgeBloodTemp		: CEntityTemplate;
	var dodgeBloodAddTemp		: CEntityTemplate;
	function check_special_dodges()
	{	
		if ( GetWitcherPlayer().GetHorseManager().IsItemEquippedByName( 'vampire_tome' ) )
		{
			if ( !theSound.SoundIsBankLoaded("monster_dettlaff_vampire.bnk") )
			{
				theSound.SoundLoadBank( "monster_dettlaff_vampire.bnk", true );
			}
		
			if ( !dodge_lock )
			{
				if ( animspeedmult_dodge.Size() == 0 )
				{
					animspeedmult_dodge_val = 1.5;
					if ( other_speed_mult !=0 )
					{
						theGame.GetEntityByTag('storm_eye_effect').DestroyEffect('storm_eye');
						animspeedmult_dodge_val += other_speed_mult - 1;
					}
					if ( !thePlayer.HasBuff( EET_Blizzard ) && !thePlayer.HasBuff( EET_EyeOfTheStorm ) )
					{
						animspeedmult_dodge.PushBack( thePlayer.SetAnimationSpeedMultiplier( animspeedmult_dodge_val ) );
						//theGame.witcherLog.AddMessage("DODGE SPEED  = " + animspeedmult_dodge_val );
					}
				}
			
				theGame.GetEntitiesByTag('spells_dodge_effect',entities);
				for( i=0; i<entities.Size(); i+=1 )
				{
					entities[i].RemoveTag('spells_dodge_effect');
					entities[i].StopAllEffects();
					entities[i].DestroyAfter(5);
				}

				if ( !dodgeBloodTemp )
				{
					dodgeBloodTemp = getQSSpawner().BloodMoonSpells.blood_moon_dodge;
				}
				if ( !dodgeBloodAddTemp )
				{
					dodgeBloodAddTemp = getQSSpawner().BloodMoonSpells.blood_moon_dodge_start_end;
				}
			
				dodge_effect = theGame.CreateEntity( dodgeBloodTemp, thePlayer.GetWorldPosition() );
				dodge_effect.AddTag('spells_dodge_effect');
				dodge_effect.PlayEffect('blood_cloud');
				
				dodge_blood_add = theGame.CreateEntity( dodgeBloodAddTemp, thePlayer.GetWorldPosition(), thePlayer.GetWorldRotation() );
				dodge_blood_add.PlayEffect('blood');
				dodge_blood_add.StopAllEffectsAfter(0.5);
				dodge_blood_add.DestroyAfter(3);
				
				thePlayer.SoundEvent("monster_dettlaff_vampire_movement_whoosh_med");
				thePlayer.SetVisibility ( false );
				thePlayer.SetImmortalityMode( AIM_Invulnerable, AIC_Combat );
				thePlayer.SetCanPlayHitAnim(false);
				thePlayer.AddBuffImmunity_AllNegative('god_spells', true);
				thePlayer.EnableCharacterCollisions(false);
				
				AddTimer( 'special_dodge_actual', 0.0001, true );
				
				dodge_lock = true;
				
				AddTimer( 'special_dodge_end_safelock', 3 );
				
				isInSpecialDodge = true;
			}
		}
		else
		if ( GetWitcherPlayer().GetHorseManager().IsItemEquippedByName( 'assassin_tome' ) )
		{
			if ( !theSound.SoundIsBankLoaded("monster_dettlaff_vampire.bnk") )
			{
				theSound.SoundLoadBank( "monster_dettlaff_vampire.bnk", true );
			}
		
			if ( !dodge_lock )
			{
				if ( animspeedmult_dodge.Size() == 0 )
				{
					animspeedmult_dodge_val = 1.5;
					if ( other_speed_mult !=0 )
					{
						theGame.GetEntityByTag('storm_eye_effect').DestroyEffect('storm_eye');
						animspeedmult_dodge_val += other_speed_mult - 1;
					}
					if ( !thePlayer.HasBuff( EET_Blizzard ) && !thePlayer.HasBuff( EET_EyeOfTheStorm ) )
					{
						animspeedmult_dodge.PushBack( thePlayer.SetAnimationSpeedMultiplier( animspeedmult_dodge_val ) );
						//theGame.witcherLog.AddMessage("DODGE SPEED  = " + animspeedmult_dodge_val );
					}
				}
			
				theGame.GetEntitiesByTag('spells_dodge_effect',entities);
				for( i=0; i<entities.Size(); i+=1 )
				{
					entities[i].RemoveTag('spells_dodge_effect');
					entities[i].StopAllEffects();
					entities[i].DestroyAfter(5);
				} 	
				
				if ( !dodgeAssassinTemp )
				{
					dodgeAssassinTemp = getQSSpawner().CommonSpells.assassin_dodge;
				}
				dodge_effect = theGame.CreateEntity( dodgeAssassinTemp, thePlayer.GetWorldPosition() );
				dodge_effect.AddTag('spells_dodge_effect');
				dodge_effect.PlayEffect('assassin_smoke');
				dodge_effect.PlayEffect('assassin_smoke_begin');dodge_effect.PlayEffect('assassin_smoke_begin');
				
				thePlayer.SoundEvent("monster_dettlaff_vampire_movement_whoosh_med");
				thePlayer.SetVisibility ( false );
				//thePlayer.PlayEffect('him_smoke_orig');
				thePlayer.SetImmortalityMode( AIM_Invulnerable, AIC_Combat );
				thePlayer.SetCanPlayHitAnim(false);
				thePlayer.AddBuffImmunity_AllNegative('god_spells', true);
				thePlayer.EnableCharacterCollisions(false);
				
				AddTimer( 'special_dodge_actual', 0.0001, true );
				
				dodge_lock = true;
				
				AddTimer( 'special_dodge_end_safelock', 3 );
				
				if( theInput.IsActionPressed( 'CbtRoll' ) )
				{
					AddTimer( 'special_dodge_assassin_add_effect', 0.3 );
				}
				
				isInSpecialDodge = true;
			}
		}
	}
	timer function special_dodge_assassin_add_effect ( time : float , id : int )
	{
		dodge_effect.PlayEffect('assassin_smoke');
	}
	
	timer function special_dodge_actual ( time : float , id : int )
	{
		if ( theGame.GetEntityByTag( 'spells_dodge_effect' ) )
		{
			theGame.GetEntityByTag( 'spells_dodge_effect' ).TeleportWithRotation( thePlayer.GetWorldPosition(), thePlayer.GetWorldRotation() );
			if ( thePlayer.GetVisibility() /*&& !GetWitcherPlayer().GetHorseManager().IsItemEquippedByName( 'assassin_tome' )*/ )
			{
				thePlayer.SetVisibility ( false );
			}
		}
		else
		{
			RemoveTimer('special_dodge_actual');
		}
	}
	
	function special_dodges_cancel()
	{
		dodge_lock = false;
		AddTimer('cancel_special_dodge', 0.3 );
	}
	timer function cancel_special_dodge ( time : float , id : int )
	{
		if ( !dodge_lock )
		{
			special_dodge_end();
		}
	}
	
	function special_dodge_end()
	{
		AddTimer('cancel_blood_dodge_timer', 0.2 );
		
		dodge_effect.StopEffect('blood_cloud');
		dodge_effect.PlayEffect('assassin_smoke_end');
		
		RemoveTimer( 'special_dodge_end_safelock' );
		
		reset_dodge_speed_spells();
		
		if ( GetWitcherPlayer().GetHorseManager().IsItemEquippedByName( 'vampire_tome' ) )
		{
			dodge_blood_add = theGame.CreateEntity( dodgeBloodAddTemp, thePlayer.GetWorldPosition() );
			dodge_blood_add.CreateAttachment( theGame.GetEntityByTag( 'spells_dodge_effect' ) );
			dodge_blood_add.PlayEffect('blood');
			dodge_blood_add.StopAllEffectsAfter(0.5);
			dodge_blood_add.DestroyAfter(3);
		}
	}
	
	timer function cancel_blood_dodge_timer ( time : float , id : int )
	{
		if ( !dodge_lock )
		{
			//theGame.witcherLog.AddMessage("cancel_blood_dodge_timer" );
		
			theGame.GetEntitiesByTag('spells_dodge_effect',entities);
			for( i=0; i<entities.Size(); i+=1 )
			{
				entities[i].StopAllEffects();
				entities[i].DestroyAfter(5);
				entities[i].RemoveTag('spells_dodge_effect');
			} 	
			
			if ( thePlayer.GetCurrentStateName() != 'camera_wildhunt_evade' )
			{
				thePlayer.SetVisibility ( true );
				if( !is_inside_energy && !is_inside_veil && !SPGetSpiritualBlade().sakura && spell_name != 'zeitgeist' )
				{
					thePlayer.EnableCharacterCollisions(true);
				}
				thePlayer.SetImmortalityMode( AIM_None, AIC_Combat );	
				thePlayer.SetCanPlayHitAnim(true);
			}
			//thePlayer.DestroyEffect('him_smoke_orig');
			thePlayer.RemoveBuffImmunity_AllNegative('god_spells');
			
			isInSpecialDodge = false;
		}
	}
	
	timer function special_dodge_end_safelock ( time : float , id : int )
	{
		dodge_lock = false;
		//theGame.witcherLog.AddMessage("Dodge End SAFELOCK");
		special_dodge_end();
	}
	
	function reset_dodge_speed_spells()
	{
		if ( animspeedmult_dodge.Size() != 0 )
		{
			for( i=0; i<animspeedmult_dodge.Size(); i+=1 )
			{
				thePlayer.ResetAnimationSpeedMultiplier( animspeedmult_dodge[i] );
			}
			animspeedmult_dodge.Clear();
		}
	}
	
	timer function assassin_check_for_attacks ( time : float , id : int )
	{
	
		if ( is_holding_sword_spells() && thePlayer.GetCurrentStateName() != 'CombatFists' && thePlayer.IsInCombatAction() 
			&& ( thePlayer.GetCombatAction() == EBAT_LightAttack || thePlayer.GetCombatAction() == EBAT_HeavyAttack ) )
		{
			if ( animspeedmult_attack.Size() == 0 )
			{
				animspeedmult_attack_val = 1 + MinF( 0.5, ( get_spellpower_spells( true ) * 0.2 ) );
				if ( other_speed_mult !=0 )
				{
					animspeedmult_attack_val += other_speed_mult - 1;
				}
				
				if ( !thePlayer.HasBuff( EET_Blizzard ) && !thePlayer.HasBuff( EET_EyeOfTheStorm ) )
				{
					animspeedmult_attack.PushBack( thePlayer.SetAnimationSpeedMultiplier( animspeedmult_attack_val ) );
				}
				//theGame.witcherLog.AddMessage("ATTACK SPEED  = " + animspeedmult_attack_val );
			}
		}
		else
		{
			reset_att_speed_spells();
		}
		
		if ( !thePlayer.HasBuff( EET_AssassinBless ) )
		{
			reset_att_speed_spells();
			//theGame.witcherLog.AddMessage("TIMER REMOVED");
			RemoveTimer( 'assassin_check_for_attacks' );
		}
	}
	function reset_att_speed_spells()
	{
		if ( animspeedmult_attack.Size() != 0 )
		{
			for( i=0; i<animspeedmult_attack.Size(); i+=1 )
			{
				thePlayer.ResetAnimationSpeedMultiplier( animspeedmult_attack[i] );
			}
			animspeedmult_attack.Clear();
		}
	}
	
	/*
	timer function horizon_spell_appearance ( time : float , id : int )
	{
		var i 				: int;
		var ids 			: array<SItemUniqueId>;
	
		thePlayer.GetInventory().GetAllItems(ids);
		for( i = 0; i < ids.Size(); i+=1 )
		{
			if( thePlayer.GetInventory().IsItemMounted( ids[i] ) )
			{
				thePlayer.GetInventory().DespawnItem( ids[i] );
			}
		}
		
		ids = thePlayer.GetInventory().GetHeldWeapons();
		for( i = 0; i < ids.Size(); i+=1 )
		{
			thePlayer.GetInventory().GetItemEntityUnsafe( ids[i] ).SetHideInGame( true );
		}
		
		thePlayer.ApplyAppearance( 'ulacile_noshadows' );
	}
	timer function remove_horizon_spell_effects ( time : float , id : int )
	{
		thePlayer.StopEffect('invisible_spells');
			SPGetSpiritualBlade().StopEffect('invisible_spells');
			SPGetSpiritualBlade().blade.StopEffect('invisible_spells');
		thePlayer.ResetTemporaryAttitudeGroup(3);
		thePlayer.SetGameplayVisibility( true );
		thePlayer.StopEffect('disappear_and_appear_spells');	
			SPGetSpiritualBlade().StopEffect('disappear_and_appear_spells');
			SPGetSpiritualBlade().blade.StopEffect('disappear_and_appear_spells');
	}
	*/
	timer function remove_horizon_spell ( time : float , id : int )
	{
		thePlayer.RemoveBuff( EET_Invisibilityspell );
	}
	
	function set_other_speed_mult( val : float )
	{
		other_speed_mult = val;
		
		sleep_mod = val;
		
		if ( val == 0 )
		{
			reset_att_speed_spells();
			reset_dodge_speed_spells();
			
			sleep_mod = 1;
		}
	}
	
	
	function show_spell_tooltip( optional scrolling : bool )	// NEXTGEN
	{
		var text 		: string;
		var notificationData : W3NotificationData;
	
		manual_aim_spells.Clear();
	
		process_items__tooltip( text, scrolling );	// NEXTGEN
		
		text = simpleTooltipText() + text + "</font>";
		
		theGame.GetGuiManager().ShowNotification( text, 9000000 );
	}
	
	
	function simpleTooltipText() : string
	{
		return "<font size=\"20\">";
	}
	function advTooltipFontItemName() : string
	{
		return "<font size=\"21\" color=\"#034077\">";
	}
	function advTooltipFontDamage() : string
	{
		return "<font size=\"17\">";
	}
	function advTooltipFontText() : string
	{
		return "<font size=\"20\">";
	}
	
	function show_spell_advanced_tooltip( optional dontCloseMini : bool, optional scrolling : bool )	// NEXTGEN
	{
		var text 				: string;
		
		if ( !dontCloseMini )
		{
			//closetooltip();		// NEXTGEN
		}
		
		manual_aim_spells.Clear();
	
		//if ( collect_spell_info( chosenString, text) )
		collect_spell_info( chosenString, text, scrolling );	// NEXTGEN
		{
			//TutorialMessagesEnable(true);
			//theGame.GetTutorialSystem().TutorialStart(false);	
			messageSpells = new W3TutorialPopupData in theGame;
			messageSpells.managerRef = theGame.GetTutorialSystem();
			messageSpells.scriptTag = 'aaa';
			messageSpells.duration = -1;
			messageSpells.autosize = false;
			messageSpells.canBeShownInMenus = true;
			messageSpells.posX = 0.01;
			messageSpells.posY = -0.07;
		
			//theGame.ClosePopup( 'TutorialPopup');
			//
			text = advTooltipFontText() + text + "</font>";
			
			messageSpells.messageText = text;
			theGame.RequestPopup( 'TutorialPopup',  messageSpells );
		}
		
		/*
		
		if (AdvPopupData)
		{
			delete AdvPopupData;
		}
		
		AdvPopupData = new BookPopupFeedback in theGame.GetGuiManager();
		AdvPopupData.SetMessageTitle( "SPELLS" );
		AdvPopupData.SetMessageText( text );
		AdvPopupData.singleBookMode = false;

		theGame.RequestMenu('PopupMenu', AdvPopupData);
		
		*/
		
	}
	
	
	timer function safelock_reset_state ( time : float , id : int )
	{
		if ( !alternate )
		{
			PushState('Vigil_Dreaming');
		}
		//theGame.witcherLog.AddMessage("vigil dreaming safelock");
	}
	
	timer function reset_teleport_camera_spells ( time : float , id : int )
	{
		thePlayer.LockCameraToTarget(false);
	}
	timer function reset_teleport_actorlock_spells ( time : float , id : int )
	{
		thePlayer.LockActorToTarget(false);
	}
	timer function reset_teleport_hardlock_spells ( time : float , id : int )
	{
		thePlayer.HardLockToTarget(false);
	}
	timer function space_distort_spell_end2 ( time : float , id : int )
	{
		thePlayer.SetImmortalityMode( AIM_None, AIC_Combat );	
		thePlayer.SetCanPlayHitAnim(true);
		thePlayer.RemoveBuffImmunity_AllNegative('god_spells_teleport');
		//if( !is_inside_energy && !is_inside_veil )
		//{
		//	thePlayer.EnableCharacterCollisions(true);
		//}
	}
	
	timer function space_distort_spell_end( time : float , id : int )
	{
		var endtime					: float;
		var targetPosition,newPos		: Vector;
		
		if ( actor && actor.IsAlive() && spells_checkAttitude( actor ) && actor.GetDistanceFromGround( 1.5 ) < 1.f )
		{
			endtime = 0.5;
		
			targetPosition = actor.GetWorldPosition() - actor.GetWorldForward() * 1.5;
			targetPosition = TraceFloor( targetPosition );
			
			if( !theGame.GetWorld().NavigationFindSafeSpot( targetPosition, 0.3, 0.3 , newPos ) )
			{
				theGame.GetWorld().NavigationFindSafeSpot( targetPosition, 0.3, 3 , newPos );
				targetPosition = newPos;
			}
			
			thePlayer.TeleportWithRotation( TraceFloor( targetPosition ), actor.GetWorldRotation() );
			GetWitcherPlayer().SetCustomRotationTowards( 'spell_teleport', actor, 1080.f, endtime );
		
			Spells_drain_stamina_custom( 10, 0.5 );
		}
		
		/*
		if ( !actorlock_orig )
		{
			AddTimer('reset_teleport_actorlock_spells', endtime );
		}
		*/
			
		theGame.GetGameCamera().Activate( 0.35 );
		
			
		if ( !hardlock )
		{
			
		}
		if ( !cameralock_orig )
		{
			
		}
			
		thePlayer.SoundEvent("magic_yennefer_q310_spell_03");
		
		this.PushState( 'Vigil_Dreaming' );
	}
	
	timer function death_from_behind_spell_end( time : float , id : int )
	{
		var endtime				: float;
		var targetPosition		: Vector;
		var swordid 			: SItemUniqueId;
		var sword 				: CEntity;
		var effect_sword		: CEntity;
		var effect_tel             : CEntity;
		var tel_pos, newPos		: Vector;
		
		if ( actor && actor.IsAlive() && spells_checkAttitude( actor ) && actor.GetDistanceFromGround( 1.5 ) < 1.f )
		{
			endtime = 0.5;
		
			targetPosition = actor.GetWorldPosition() - actor.GetWorldForward() * 1.5;
			targetPosition = TraceFloor( targetPosition );
			
			if( !theGame.GetWorld().NavigationFindSafeSpot( targetPosition, 0.3, 0.3 , newPos ) )
			{
				theGame.GetWorld().NavigationFindSafeSpot( targetPosition, 0.3, 3 , newPos );
				targetPosition = newPos;
			}
			
			thePlayer.TeleportWithRotation( TraceFloor( targetPosition ), actor.GetWorldRotation() );
			GetWitcherPlayer().SetCustomRotationTowards( 'spell_teleport', actor, 1080.f, endtime );
		
			Spells_drain_stamina_custom( ( Spells_overall_stamina_cost() / 2 ), 0.5 );
			
			swordid = thePlayer.GetInventory().GetCurrentlyHeldSword();
			sword = thePlayer.GetInventory().GetItemEntityUnsafe(swordid);
			
			effect_sword = (CEntity)theGame.CreateEntity( getQSSpawner().ScrollofBeauty.scroll_of_beauty_effects, GetWorldPosition());
			effect_sword.CreateAttachment( sword );
			effect_sword.PlayEffect('sword_trail');
			effect_sword.DestroyAfter(2);
			
			tel_pos = targetPosition;
			tel_pos.Z += 2;
			
			//common_effect.PlayEffect('kinda_blur2');
			
			effect_tel = theGame.CreateEntity( getQSSpawner().ScrollofBeauty.scroll_of_beauty_effects, tel_pos );
			effect_tel.PlayEffect('teleport_out');
			effect_tel.DestroyAfter(5);
			effect_tel.SoundEvent("magic_ciri_appear");
			
			if ( !is_holding_sword_spells() )
			{
				this.PushState( 'Vigil_Dreaming' );
			}
			else if( theGame.GetInGameConfigWrapper().GetVarValue( 'Gameplay', 'AutomaticFinishersEnabled' ) == "true" )
			{
				AddTimer('check_for_finisher_hack', 0.f, true );
				AddTimer('check_for_finisher_hack_cancel', 1 );
			}
		}
		else
		{
			this.PushState( 'Vigil_Dreaming' );
		}
		theGame.GetGameCamera().Activate( 0.35 );
		
	}
	timer function check_for_finisher_hack( time : float , id : int )
	{
		if( thePlayer.GetFinisherVictim() )
		{
			if ( GetMagicAddCombat().active )
			{
				GetMagicAddCombat().OnAttackInterruptFinisher();
			}
		
			//theGame.witcherLog.AddMessage("<font size=\"40\">" + "FINISHER" + "</font>"  );
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT' );
			thePlayer.AddTimer( 'PerformFinisher', 0.0 );
			RemoveTimer('check_for_finisher_hack');
		}
	}
	timer function check_for_finisher_hack_cancel( time : float , id : int )
	{
		RemoveTimer('check_for_finisher_hack');
	}
	
	timer function set_player_invisible_beauty( time : float , id : int )
	{
		var effect_entity 		: CEntity;
		var position 			: Vector;
		
		position = thePlayer.GetWorldPosition() /*+ thePlayer.GetWorldForward()*0.5*/;
		
		effect_entity = theGame.CreateEntity( getQSSpawner().ScrollofBeauty.scroll_of_beauty_effects, position );
		effect_entity.PlayEffect('teleport_in');
		effect_entity.DestroyAfter(5);
		
		//common_effect.PlayEffect('kinda_blur2');
	}
	timer function death_from_behind_spell_effect( time : float , id : int )
	{
		//common_effect.PlayEffect('kinda_blur2');
		thePlayer.PlayEffect('him_smoke_sun');
	}
	timer function death_from_behind_spell_interrupt( time : float , id : int )
	{
		can_interrupt = true;
		thePlayer.DestroyEffect('him_smoke_sun');
		//thePlayer.PlayEffect('yrden_shock');
	}
	timer function death_from_behind_spell_end2 ( time : float , id : int )
	{
		thePlayer.SetImmortalityMode( AIM_None, AIC_Combat );	
		thePlayer.SetCanPlayHitAnim(true);
		thePlayer.RemoveBuffImmunity_AllNegative('god_spells_teleport_beauty');
	}
	
	timer function teleport_spells_remove_timescales ( time : float , id : int )
	{
		theGame.RemoveTimeScale( theGame.GetTimescaleSource(ETS_ThrowingAim) );
		tel_spell_active = false;
	}
	
	
	timer function checking_everything ( time : float , id : int )
	{
		if ( !GetMagicEffectRight() || !GetMagicEffectLeft() )
		{
			if ( !GetMagicEffectRight() )
			{
				thePlayer.GetBoneWorldPositionAndRotationByIndex( thePlayer.GetBoneIndex( 'r_forearm' ), bonePosition, boneRotation );
				
				effect = theGame.CreateEntity( getQSSpawner().Swordless.hands, thePlayer.GetWorldPosition(), thePlayer.GetWorldRotation() );
				effect.CreateAttachmentAtBoneWS( thePlayer, 'r_forearm', bonePosition, boneRotation );
				effect.AddTag('magic_spell_right_hand_fx');
			}
			if ( !GetMagicEffectLeft() )
			{
				thePlayer.GetBoneWorldPositionAndRotationByIndex( thePlayer.GetBoneIndex( 'l_forearm' ), bonePosition, boneRotation );
				
				effect = theGame.CreateEntity( getQSSpawner().Swordless.hands, thePlayer.GetWorldPosition(), thePlayer.GetWorldRotation() );
				effect.CreateAttachmentAtBoneWS( thePlayer, 'l_forearm', bonePosition, boneRotation );
				effect.AddTag('magic_spell_left_hand_fx');
			}
		}
		
		if  ( 	
				VecDistance( GetWitcherPlayer().GetWorldPosition(), GetMagicEffectRight().GetWorldPosition() ) > 5.f 
				||
				VecDistance( GetWitcherPlayer().GetWorldPosition(), GetMagicEffectLeft().GetWorldPosition() )  > 5.f 
			)
		{
			GetMagicEffectRight().Destroy();
			GetMagicEffectLeft().Destroy();
			
			//theGame.witcherLog.AddMessage("MAGIC HANDS MISSING   "  );
		}
		
		if ( can_init_swordless_spells() )
		{
			if ( !GetMagicDreamer().active )
			{
				GetMagicDreamer().init_swordless_spells();
			}
		}
		else if ( GetMagicDreamer().active && GetMagicDreamer().GetCurrentStateName() == 'Dreamer_Waiting' )
		{
			GetMagicDreamer().PushState('Dreamer_Dreaming');
		}
		
		create_sword_standard_effects();
		
		check_radial_menu();
		
		if ( theGame.IsDialogOrCutscenePlaying() || thePlayer.IsSwimming() ) 
		{	
			thePlayer.RemoveBuff( EET_Abysswatcher );
			thePlayer.RemoveBuff( EET_AssassinBless );
			thePlayer.RemoveBuff( EET_BlackfireShield );
			thePlayer.RemoveBuff( EET_Energyshield );
			thePlayer.RemoveBuff( EET_EyeOfTheStorm );
			thePlayer.RemoveBuff( EET_Invisibilityspell );
			thePlayer.RemoveBuff( EET_QuilegShield );
			thePlayer.RemoveBuff( EET_Wintershield ); 
			thePlayer.RemoveBuff( EET_WeakeningAura );
			
		}
		
		
		//theGame.witcherLog.AddMessage("Vigil_Dreaming   "  );
		
		if ( thePlayer.IsCiri() || !GetWitcherPlayer() )
		{
			if ( FactsQuerySum( "_spells_geralt_is_absent" ) <= 0 )
			{
				FactsAdd( "_spells_geralt_is_absent", 1, -1 );
				//theGame.witcherLog.AddMessage("CIRI WENT TO PLAY");
			}
		}
		else
		{
			if ( FactsQuerySum( "_spells_geralt_is_absent" ) > 0 )
			{
				FactsRemove("_spells_geralt_is_absent");
				this.Destroy();
				GetMagicDreamer().Destroy();
				//theGame.witcherLog.AddMessage("KILLING VIGIL");
			}
		}
		
		
		if ( GetMagicDreamer().active && GetMagicDreamer().can_cast_swordless_animation && swordless_walk_interrupt && GetCurrentStateName() != 'Spell_New_Roll' && !GetMagicDreamer().meleeInProgress )
		{
			if ( theInput.GetActionValue('GI_AxisLeftY') !=0 || theInput.GetActionValue('GI_AxisLeftX') !=0 )
			{
				thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT' );
				GetMagicDreamer().PushState('Dreamer_Waiting');
				GetMagicDreamer().magicalSword.forceDeInit();
				
				GetMagicVigil().PushState( 'Vigil_Dreaming' );
			}
		}
		
		if ( !GetMagicDreamer().active && state_name == 'SwordRingSpells' && is_in_custom_anim && can_interrupt && spell_name != 'lukatiel_sword' )
		{
			if ( theInput.GetActionValue('GI_AxisLeftY') !=0 || theInput.GetActionValue('GI_AxisLeftX') !=0 )
			{
				thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT' );
				this.PushState( 'Vigil_Dreaming' );
			}
		}
		/*
		if ( GetMagicAddCombat().active && !GetMagicDreamer().active && state_name != 'SwordRingSpells' && is_in_custom_anim && can_interrupt )
		{
			if ( theInput.GetActionValue('GI_AxisLeftY') !=0 || theInput.GetActionValue('GI_AxisLeftX') !=0 )
			{
				thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT' );
				this.PushState( 'Vigil_Dreaming' );
				GetMagicAddCombat().OnAttackInterrupt();
			}
		}
		*/
		if ( theGame.IsDialogOrCutscenePlaying() ) 
		{	
			if ( FactsQuerySum( "_spells_geralt_is_in_cutscene" ) <= 0 )
			{
				FactsAdd( "_spells_geralt_is_in_cutscene", 1, -1 );
			}
		}
		else
		{
			if ( FactsQuerySum( "_spells_geralt_is_in_cutscene" ) > 0 )
			{
				FactsRemove("_spells_geralt_is_in_cutscene");
				vigil_register_events( true );
				//theGame.witcherLog.AddMessage("KILLING VIGIL");
			}
		}
		
		
		if ( FactsQuerySum( "sneakyEntityAssumedControls" ) > 0 )
		{
			FactsRemove("sneakyEntityAssumedControls");
			
			if ( GetArdatBow().ardat_bow_active )
			{
				GetArdatBow().Register_Ardat_Keys_MainState();
				//theGame.witcherLog.AddMessage("Register Ardat Keys");
			}
			
			spells_removeStealthInappropriteSpells();
		}
		if ( FactsQuerySum( "sneakyEntityLeftControls" ) > 0 )
		{
			FactsRemove("sneakyEntityLeftControls");
			
			if ( GetArdatBow().ardat_bow_active )
			{
				GetArdatBow().Register_Ardat_Keys_MainState();
				//theGame.witcherLog.AddMessage("Register Ardat Keys");
				
				if ( GetArdatBow().ardat_aiming )
				{
					GetArdatBow().OnDeinit_ardat_aiming( true );
				}
			}
			else if ( GetMagicDreamer().active )
			{
				register_swordless_input_spells();
				//theGame.witcherLog.AddMessage("Register MagicDreamer Keys");
			}
			else if ( SPGetSpiritualBlade().active )
			{
				SPGetSpiritualBlade().registerInputs();
				//theGame.witcherLog.AddMessage("Register SpiritualBlade Keys");
			}
			else if ( GetMagicAddCombat().active )
			{
				GetMagicAddCombat().MCombatRegisterListeners();
				//theGame.witcherLog.AddMessage("Register MagicAdd Keys");
			}
			
			if ( alternate )
			{
				PushState('Vigil_Dreaming');
			}
			
			if ( is_in_manual_aiming )
			{
				clean_manual_aiming();
			}
		}
		
		if ( GetArdatBow().ardat_bow_active )
		{
			if ( FactsQuerySum("stealth_ArdatBowActive") <= 0 )
			{
				FactsAdd( "stealth_ArdatBowActive",, 5);
			}
		}
		else
		{
			if ( FactsQuerySum("stealth_ArdatBowActive") > 0 )
			{
				FactsRemove( "stealth_ArdatBowActive" );
			}
		}
	}
	
	public function set_swordless_walk_interrupt( value : bool )
	{
		swordless_walk_interrupt = value;
	}
	
	
	
	function create_transference_body_trails2( stoptime : float )	
	{
		var ents_destroy		: array< CEntity >;
		var effect_entity3		: CEntity;
		var bonenames			: array< name >;

		theGame.GetEntitiesByTag('transference_body_trails_effects_spells', ents_destroy );
		for( i=0; i<ents_destroy.Size(); i+=1 )
		{
			ents_destroy[i].PlayEffect('trails');
			ents_destroy[i].StopAllEffectsAfter(2);
			ents_destroy[i].BreakAttachment();
			ents_destroy[i].DestroyAfter(8);
		}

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
			effect_entity3 = SpellsCreateFXEntityAtBoneTemp( getQSSpawner().Transference.transference_spell, bonenames[i], true, thePlayer );
			effect_entity3.PlayEffect('trails');
			effect_entity3.StopAllEffectsAfter( stoptime );
			effect_entity3.DestroyAfter( stoptime + 4 );
			effect_entity3.AddTag('transference_body_trails_effects_spells');
		}
	}
	
	
	
	
	timer function pure_form_spell_end( time : float , id : int )
	{
		var endtime					: float;
		var targetPosition,newPos		: Vector;
		
		if ( actor && actor.IsAlive() && spells_checkAttitude( actor ) && actor.GetDistanceFromGround( 1.5 ) < 1.f )
		{
			if ( thePlayer.GetVisibility() )
			{
				thePlayer.SetVisibility ( false );
			}
		
			endtime = 0.5;
		
			targetPosition = actor.GetWorldPosition() - actor.GetWorldForward() * 1.5;
			targetPosition = TraceFloor( targetPosition );
			
			if( !theGame.GetWorld().NavigationFindSafeSpot( targetPosition, 0.3, 0.3 , newPos ) )
			{
				theGame.GetWorld().NavigationFindSafeSpot( targetPosition, 0.3, 3 , newPos );
				targetPosition = newPos;
			}
			
			thePlayer.TeleportWithRotation( TraceFloor( targetPosition ), actor.GetWorldRotation() );
			GetWitcherPlayer().SetCustomRotationTowards( 'spell_teleport', actor, 1080.f, endtime );
		
			Spells_drain_stamina_custom( 10, 0.5 );
			
			vamp_effect_tel = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().BloodMoonSpells.bloodmoon_effects, true, thePlayer );
			vamp_effect_tel.PlayEffect('bats1');
			vamp_effect_tel.DestroyAfter(5);
			
			vamp_smoke = theGame.CreateEntity( getQSSpawner().BloodMoonSpells.blood_moon_dodge, thePlayer.GetWorldPosition() );
			vamp_smoke.PlayEffect('blood_cloud');vamp_smoke.PlayEffect('blood_cloud');vamp_smoke.PlayEffect('blood_cloud');
			vamp_smoke.StopEffect('blood_cloud');
			vamp_smoke.DestroyAfter(5);
			
			
			AddTimer( 'vamp_effect_add', 0.1 );
			AddTimer( 'vamp_effect_tel_smoke', 0.000001, true );
			
			//SoundEvent("monster_dettlaff_monster_combat_construct_dash_vfx");
			thePlayer.SoundEvent("magic_yennefer_q310_spell_03");
		}
		else
		{
			AddTimer( 'vamp_visibilty', 0.0 );
		}
		
		theGame.GetGameCamera().Activate( 0.35 );
			
		
		this.PushState( 'Vigil_Dreaming' );
	}
	
	timer function vamp_effect_add ( time : float , id : int )
	{
		vamp_effect_tel.BreakAttachment();
		AddTimer( 'vamp_visibilty', 0.3 );
	}
	
	timer function vamp_visibilty ( time : float , id : int )
	{
		if ( !dodge_lock )
		{
			thePlayer.SetVisibility ( true );
		}
		vamp_effect_tel_smoke_cancel();
	}
	
	timer function vamp_effect_tel_smoke ( time : float , id : int )
	{
		if ( thePlayer.GetVisibility() )
		{
			thePlayer.SetVisibility ( false );
		}

		smoke_move = vamp_smoke.GetWorldPosition() - VecFromHeading( AngleNormalize180( actor.GetHeading()
												  - NodeToNodeAngleDistance( vamp_smoke, actor) ) ) 
												  * 0.95
												  ;
	
		if( VecDistance( actor.GetWorldPosition(), vamp_smoke.GetWorldPosition() ) >= 0.99 )
		{	
			vamp_smoke.Teleport( TraceFloor( smoke_move ) );	 
		}
		else
		{
			vamp_effect_tel_smoke_cancel();
			//theGame.witcherLog.AddMessage("vamp_effect_tel_smoke_cancel");
		}
		
		
	}
	function vamp_effect_tel_smoke_cancel()
	{
		smoke_move.Z -= 10;
		vamp_smoke.Teleport( smoke_move );
		RemoveTimer('vamp_effect_tel_smoke');	
	}
	
	
	timer function pure_form_spell_end2 ( time : float , id : int )
	{
		thePlayer.SetImmortalityMode( AIM_None, AIC_Combat );	
		thePlayer.SetCanPlayHitAnim(true);
		thePlayer.RemoveBuffImmunity_AllNegative('vamp_spells_teleport');
	}
	
	
	function ardent_end()
	{
		var ents_destroy							: array< CEntity >;
	
		dodge_lock = false;
	
		theGame.GetEntitiesByTag('ardent_body_trails_effects_spells', ents_destroy );
		for( i=0; i<ents_destroy.Size(); i+=1 )
		{
			ents_destroy[i].StopAllEffects();
			ents_destroy[i].DestroyAfter(5);
		}
	
		actor.EnablePathEngineAgent( true );
		
		thePlayer.GetRootAnimatedComponent().SetUseExtractedMotion(true);
		thePlayer.DestroyEffect('him_smoke_ardent');
		
		thePlayer.SetImmortalityMode( AIM_None, AIC_Combat );	
		thePlayer.SetCanPlayHitAnim(true);
		thePlayer.RemoveBuffImmunity_AllNegative('ardent_spell');
		
		thePlayer.ResetAnimationSpeedMultiplier( slow_id_ardent );
		theGame.RemoveTimeScale( theGame.GetTimescaleSource(ETS_ThrowingAim) );
		
		//LockEntryFunction(false);
		
		//theGame.witcherLog.AddMessage("ARDENT END");
	}
	
	var wraith_instakill : CActor;
	timer function killWraithDelay_Spells( time : float , id : int )
	{
		wraith_instakill.Kill( 'wraith_instakill_spells', true, thePlayer );
	}
	
	/*
	event OnNewRollSpells( action : SInputAction )
	{
		if ( IsPressed(action) )
		{
			//theGame.witcherLog.AddMessage("OnNewRollSpells");
		
			if ( can_interrupt_custom_spells() )
			{
				thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT' );
				this.PushState( 'Vigil_Dreaming' );
			}
			if ( alternate )
			{
				this.PushState( 'Vigil_Dreaming' );
			}
		}
		
		if ( theInput.LastUsedPCInput() )
		{
			if ( IsPressed( action ) )
			{
				this.AddTimer( 'spells_rollnew', 0.01f);
			}
		}
		else
		{
			if ( IsPressed( action ) )
			{
				thePlayer.StartDodgeTimer();
			}
			else if ( IsReleased( action ) )
			{
				if ( thePlayer.IsDodgeTimerRunning() )
				{
					thePlayer.StopDodgeTimer();
					if ( !thePlayer.IsInsideInteraction() )
						this.AddTimer( 'spells_rollnew', 0.01f);
				}
			}
		}
	}
	
	timer function spells_rollnew( deltaTime : float , optional id : int)
	{
		if ( GetWitcherPlayer().GetHorseManager().IsItemEquippedByName( 'aardslow_tome' ) )
		{
			PushState('Spell_New_Roll');
		}
		else
		{
			thePlayer.EvadePressed(EBAT_Roll);
		}
	}
	*/
	
	function cancel_new_roll( optional from_roll : bool )
	{
		var ents_destroy				: array< CEntity >;
		var movementAdjustor 			: CMovementAdjustor;
		var ticket 						: SMovementAdjustmentRequestTicket;
	
		//theGame.witcherLog.AddMessage("cancel_new_roll " );
		if ( from_roll )
		{
			AddTimer('cancel_new_roll_failsafe', 0.5 );
		}
	
		can_interrupt_newroll = false;
	
		movementAdjustor = thePlayer.GetMovingAgentComponent().GetMovementAdjustor();
		ticket = movementAdjustor.GetRequest( 'new_roll_sliding_spell_slide' );
		movementAdjustor.Cancel( ticket );
	
		if ( !from_roll )
		{
			thePlayer.SetImmortalityMode( AIM_None, AIC_Combat );
			thePlayer.SetCanPlayHitAnim(true);
			thePlayer.RemoveBuffImmunity_AllNegative('spells_new_roll');
			thePlayer.EnableCharacterCollisions(true);
		}
		
		//if ( !from_roll )
		//{
			thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT', sett );
			thePlayer.GetRootAnimatedComponent().SetUseExtractedMotion(true);
		//}
		
		thePlayer.BlockAllActions( 'Spells_new_roll', false );
		
		if ( !from_roll )
		{
			thePlayer.DestroyEffect('him_smoke_new_roll');
		}
		
		theGame.GetEntitiesByTag('new_roll_body_trails', ents_destroy );
		for( i=0; i<ents_destroy.Size(); i+=1 )
		{
			ents_destroy[i].RemoveTag('new_roll_body_trails');
			ents_destroy[i].BreakAttachment();
		}
		
		thePlayer.OnCombatActionEnd();
		thePlayer.OnCombatActionEndComplete();
		thePlayer.SetIsCurrentlyDodging( false );
		
		GetArdatBow().set_ardat_evade_end();
		
		LockEntryFunction(false);
		
		GotoState( 'Vigil_Dreaming' );
	}
	timer function cancel_new_roll_failsafe( deltaTime : float , id : int)
	{
		thePlayer.SetImmortalityMode( AIM_None, AIC_Combat );
		thePlayer.SetCanPlayHitAnim(true);
		thePlayer.RemoveBuffImmunity_AllNegative('spells_new_roll');
		thePlayer.EnableCharacterCollisions(true);
		thePlayer.DestroyEffect('him_smoke_new_roll');
	}
	
	function spells_set_camera_scene( val : bool, optional enable_move : bool, optional dont_sheathe : bool )
	{
		var hud 			: CR4ScriptedHud;

		if ( val )
		{
			if ( !dont_sheathe ) { thePlayer.OnEquipMeleeWeapon(PW_None, true); }
		
			thePlayer.GetMovingAgentComponent().ResetMoveRequests();
		
			thePlayer.SetImmortalityMode( AIM_Invulnerable, AIC_Combat );
			thePlayer.SetCanPlayHitAnim(false);
			thePlayer.AddBuffImmunity_AllNegative('spells_container_examine', true);
			
			thePlayer.SetTemporaryAttitudeGroup( 'geralt_friendly', AGP_Scenes);
			if ( !enable_move ) { thePlayer.EnablePathEngineAgent( false ); }
			thePlayer.BlockAllActions( 'spells_container', true );
			
			theInput.StoreContext('Scene');
			
			if ( VecDistance2D( thePlayer.GetWorldPosition(), thePlayer.GetHorseWithInventory().GetWorldPosition() ) <= 10 )
			{
				thePlayer.GetHorseWithInventory().Teleport( thePlayer.GetWorldPosition() - thePlayer.GetWorldForward()*100 );
			}
		}
		else
		{
			thePlayer.SetImmortalityMode( AIM_None, AIC_Combat );	
			thePlayer.SetCanPlayHitAnim(true);
			thePlayer.RemoveBuffImmunity_AllNegative('spells_container_examine');
			
			thePlayer.ResetTemporaryAttitudeGroup( AGP_Scenes );
			thePlayer.EnablePathEngineAgent( true );
			thePlayer.BlockAllActions( 'spells_container', false );
			
			theInput.RestoreContext( 'Scene', true ); 
		}
	}
	
	function CreateFXEntityAtBoneSpellsGl( template : CEntityTemplate, boneName : name, attach : bool ) : CEntity
	{
		var boneRotation : EulerAngles;
		var bonePosition : Vector;
		var boneIndex : int;
		var fxEnt : CEntity;
		
		boneIndex = thePlayer.GetBoneIndex( boneName );		
		if( boneIndex == -1 )
		{
			return fxEnt;
		}
		
		if( !template )
		{
			return fxEnt;
		}
		
		thePlayer.GetBoneWorldPositionAndRotationByIndex( boneIndex, bonePosition, boneRotation );
		fxEnt = theGame.CreateEntity( template, bonePosition, boneRotation );
		
		if( attach )
		{
			fxEnt.CreateAttachmentAtBoneWS( thePlayer, boneName, bonePosition, boneRotation );
		}
		
		return fxEnt;
	}
	
	function CreateFXEntityAtTorsoSpellsCustomRotation( actorr : CActor, template : CEntityTemplate, angles : EulerAngles, attach : bool ) : CEntity
	{
		var boneRotation : EulerAngles;
		var bonePosition : Vector;
		var boneIndex : int;
		var fxEnt : CEntity;
		
		boneIndex = actorr.GetTorsoBoneIndex();		
		if( boneIndex == -1 )
		{
			return fxEnt;
		}
		
		if( !template )
		{
			return fxEnt;
		}
		
		actorr.GetBoneWorldPositionAndRotationByIndex( boneIndex, bonePosition, boneRotation );
		fxEnt = theGame.CreateEntity( template, bonePosition, angles );
		
		/*
		if( attach )
		{
			fxEnt.CreateAttachmentAtBoneWS( actorr, actorr.GetRootAnimatedComponent().GetRagdollBoneName(boneIndex), bonePosition, angles );
		}
		
		*/
		return fxEnt;
	}
	
	function create_new_roll_body_trails( start : bool )	
	{
		var i 					: int;
		var effect_entity 		: CEntity;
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
			effect_entity.AddTag('new_roll_body_trails');
			effect_entity.StopAllEffectsAfter(0.7);
			effect_entity.DestroyAfter(5);
			
			if ( start )
			{
				//effect_entity.PlayEffect('trails2');
				effect_entity.BreakAttachment();
				if ( i==0 )
				{
					effect_entity.SoundEvent("magic_ciri_disappear");
				}
			}
		}
	}
	
	
	var alphaValue 				: float;
	var ulacileDestination		: Vector;
	var threadEffect			: CEntity;
	var threadEffectEnd			: CEntity;
	var cameraStatTransfer		: CStaticCamera;
	var cameraStatTransferTime	: float;
	var component				: CComponent;
	var ulacileTransfer			: bool;
	var ulacileABBExc 			: array<EInputActionBlock>;
	var transferAnim			: name; default transferAnim = 'man_geralt_sword_dodge_pirouette_rp_f_01_spells';
	var accelerate				: float;
	
	function setTranfserAnim( val : name )
	{
		transferAnim = val;
	}
	
	function ulacileThreadTransfer( vector : Vector, targetActor : CActor, optional fromStateCast : bool )
	{
		var aSett 			: SAnimatedComponentSlotAnimationSettings;
	
		ulacileABBExc.PushBack( EIAB_Movement 				);
		ulacileABBExc.PushBack( EIAB_Sprint 				);
		ulacileABBExc.PushBack( EIAB_RunAndSprint 			);
		ulacileABBExc.PushBack( EIAB_Roll 					);		
		ulacileABBExc.PushBack( EIAB_Dodge 					);
	
		thePlayer.BlockAllActions( 'ulacileThreadTransfer', true, ulacileABBExc );
	
		threadEffect.Destroy();
		threadEffectEnd.Destroy();
	
		ulacileDestination = vector;
		alphaValue = 0;
		
		ulacileTransfer = true;
		FactsAdd("spellsUlacileTransfer",, 2 );
		
		cameraStatTransferTime = 5;
		
		if ( is_in_manual_aiming )
		{
			clean_manual_aiming();
		}
		//thePlayer.RaiseForceEvent( 'ForceIdle' );
		aSett.blendIn = 0.05f;
		if ( thePlayer.IsInCombat() )
		{
			aSett.blendOut = 0.7f;
			
			accelerate = VecDistance( thePlayer.GetWorldPosition(), ulacileDestination ) / 0.5f;
		}
		else
		{
			aSett.blendOut = 0.5f;
			
			accelerate = VecDistance( thePlayer.GetWorldPosition(), ulacileDestination ) / 0.7f;
		}
		
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( transferAnim, 'PLAYER_SLOT', aSett );
		
		thePlayer.SoundEvent("monster_dettlaff_vampire_movement_whoosh_med");
		
		AddTimer('ulacileThreadTransferTimer', 				0.0001 	/ thePlayer.GetAnimationTimeMultiplier(), true 	);
		AddTimer('ulacileThreadTransferTimerCancel', 		1		/ thePlayer.GetAnimationTimeMultiplier() 		);
		AddTimer('ulacileThreadTransferTimerPreCancel', 	0.5 	/ thePlayer.GetAnimationTimeMultiplier() 		);
		AddTimer('ulacileThreadTransferTimerPrePreCancel', 	0.4 	/ thePlayer.GetAnimationTimeMultiplier() 		);
		
		cameraStatTransfer = (CStaticCamera)theGame.CreateEntity( getQSSpawner().CommonSpells.camera_cust, ulacileDestination + Vector( 0, 0, 3 ), theCamera.GetCameraRotation() );
		
		if ( !targetActor )
		{
			threadEffect = SpellsCreateFXEntityAtBoneTemp( getQSSpawner().ClearHorizonSpell.threadSpell, 'l_middle1', true, thePlayer );
			threadEffect.DestroyAfter(3);
			
			threadEffectEnd = theGame.CreateEntity( getQSSpawner().ClearHorizonSpell.threadSpell, ulacileDestination );
			threadEffectEnd.DestroyAfter(3);
			
			threadEffect.PlayEffect('thread', threadEffectEnd );
			//threadEffectEnd.PlayEffect('threadEnd');
		}
		else if ( !fromStateCast )
		{
			threadEffect = SpellsCreateFXEntityAtBoneTemp( getQSSpawner().ClearHorizonSpell.threadSpell, 'l_middle1', true, thePlayer );
			threadEffect.DestroyAfter(0.7);
			
			component = targetActor.GetComponent('torso3effect');
			if ( component )
			{
				threadEffect.PlayEffect('thread', component );
				//theGame.witcherLog.AddMessage("component " );
			}
			else
			{
				threadEffectEnd = SpellsCreateFXEntityAtPelvisTemp( getQSSpawner().ClearHorizonSpell.threadSpell, true, targetActor );
				threadEffectEnd.DestroyAfter(0.7);
				
				threadEffect.PlayEffect('thread', threadEffectEnd );
			}
			
		}
		//cameraStatTransfer.CreateAttachment( thePlayer,,thePlayer.GetWorldPosition(), thePlayer.GetWorldRotation() );					
		
		cameraStatTransfer.deactivationDuration = cameraStatTransferTime;
		cameraStatTransfer.activationDuration 	= cameraStatTransferTime;
		cameraStatTransfer.fadeStartDuration 	= cameraStatTransferTime;
		cameraStatTransfer.fadeEndDuration 		= cameraStatTransferTime;
		cameraStatTransfer.AddTag('stat_cam_ulacile_transfer_spell');
		cameraStatTransfer.DestroyAfter(3);
		cameraStatTransfer.Run();
		
	}
	
	var startPos 		: Vector;
	var distTo			: float;
	var affPos			: Vector;
	timer function ulacileThreadTransferTimer( deltaTime : float , id : int)
	{
		if ( thePlayer.IsInCombat() )
		{
			startPos = thePlayer.GetWorldPosition();
			distTo = VecDistance( startPos, ulacileDestination );
			affPos = startPos + VecNormalize( ulacileDestination - startPos  ) * accelerate * deltaTime;

			if ( VecDistance( startPos, affPos ) < distTo )
			{
				thePlayer.Teleport( affPos );
			}
			else
			{
				RemoveTimer('ulacileThreadTransferTimer');
			}
		}
		else
		{
			if( VecDistance( thePlayer.GetWorldPosition(), ulacileDestination ) > 0.1 || alphaValue < 0.99 )
			{
				thePlayer.Teleport( LerpV( thePlayer.GetWorldPosition(), ulacileDestination, alphaValue ) );
				alphaValue += 0.01;
			}
			else
			{
				ulacileThreadTransferCancel();
			}
		}
	}	
	timer function ulacileThreadTransferTimerCancel( time : float, id : int)
	{
		ulacileThreadTransferCancel();
	}
	timer function ulacileThreadTransferTimerPreCancel( time : float, id : int)
	{
		//theGame.witcherLog.AddMessage("ulacileThreadTransferPRECancel"  );
		
		if ( thePlayer.IsInCombat() )
		{
			if ( !thePlayer.GetBIsInputAllowed() || !thePlayer.GetBIsCombatActionAllowed() )
			{
				thePlayer.OnCombatActionEnd();
			}
			
			//thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( '', 'PLAYER_SLOT' );
			
			ulacileThreadTransferCancel();
			
			if ( theInput.IsActionPressed('LockAndGuard') && !GetMagicDreamer().active )
			{
				if ( thePlayer.bLAxisReleased )
					thePlayer.ResetRawPlayerHeading();
				
				thePlayer.AddCounterTimeStamp(theGame.GetEngineTime());	
				thePlayer.SetGuarded(true);				
				thePlayer.OnPerformGuard();
			}
		}
		else
		{
			thePlayer.BlockAllActions( 'ulacileThreadTransfer', false );
		}
	
		ulacileTransfer = false;
	}
	timer function ulacileThreadTransferTimerPrePreCancel( time : float, id : int)
	{
		FactsRemove("spellsUlacileTransfer");
	}
	
	
	function ulacileThreadTransferCancel()
	{
		//theGame.witcherLog.AddMessage("ulacileThreadTransferCancel"  );
	
		threadEffect.Destroy();
		threadEffectEnd.Destroy();
	
		theGame.GetGameCamera().Activate( 0.2 );
	
		thePlayer.BlockAllActions( 'ulacileThreadTransfer', false );
		RemoveTimer( 'ulacileThreadTransferTimer' 		);
		RemoveTimer( 'ulacileThreadTransferTimerCancel' );
	}
	
	
	function findActorTarget()
	{
		var tmpActorTarget	: CActor;
	
		actor = NULL;
	
		if ( (CActor)thePlayer.GetDisplayTarget() && spells_checkAttitude( (CActor)thePlayer.GetDisplayTarget() ) )
		{
			actor = (CActor)thePlayer.GetDisplayTarget();	
		}
		else
		{
			tmpActorTarget = ((CActor) thePlayer.GetCombatActionTarget( EBAT_LightAttack ));
			
			if ( spells_checkAttitude( tmpActorTarget ) )
			{
				actor = tmpActorTarget;
			}
			
			if ( !actor )
			{
				if ( (CActor)thePlayer.GetDisplayTarget() && thePlayer.IsDisplayTargetTargetable() )
				{
					tmpActorTarget = (CActor)thePlayer.GetDisplayTarget();	
				}
				else if ( (CActor)thePlayer.GetTarget() )
				{
					tmpActorTarget = (CActor)thePlayer.GetTarget();
				}
				else if( !tmpActorTarget && thePlayer.IsCombatMusicEnabled() )
				{
					tmpActorTarget = thePlayer.moveTarget;	
				}
				
				if ( spells_checkAttitude( tmpActorTarget ) )
				{
					actor = tmpActorTarget;
				}
			}
		}
	}
	
	var firefliesQuantity : int;
	function incrementFireFlies( inc : bool )
	{
		if ( inc )
		{
			firefliesQuantity += 1;
		}
		else
		{
			firefliesQuantity -= 1;
		}
	}
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	function set_magic_item_quickslot_name( n : name )
	{
		magic_item_quickslot_name = n;
	}
	
	
	function BloodMoonValerieStream( activate : bool )
	{
		if ( activate )
		{
			BloodMoonValerieStream = new BloodMoonValerieStreamMain in this;
			BloodMoonValerieStream.init();
		}
		else
		{
			BloodMoonValerieStream.deinit();
		}
	}
	
	
	
}

state Spell_New_Roll in W3MagicVigil
{
	var i 							: int;
	var actionBlockingExceptions 	: array<EInputActionBlock>;
	var ticket 						: SMovementAdjustmentRequestTicket;
	var movementAdjustor			: CMovementAdjustor;
	var predictedDodgePos 			: Vector;
	var rawDodgeHeading				: float;
	var dodgeLength					: float;
	var dodge_time					: float;
	var ents_destroy				: array< CEntity >;

	event OnEnterState( prevStateName : name )
	{
		//if ( thePlayer.GetBIsInputAllowed() && !GetWitcherPlayer().IsCastingSign() && thePlayer.IsActionAllowed(EIAB_Roll) )
		//{
			//theGame.witcherLog.AddMessage("<font size=\"40\">" + "OnEnterState   " + "</font>"  );
		
			parent.RemoveTimer('cancel_new_roll_failsafe');
		
			actionBlockingExceptions.PushBack( EIAB_Movement 				);
			actionBlockingExceptions.PushBack( EIAB_RunAndSprint 			);
		
			if ( !theSound.SoundIsBankLoaded("magic_ciri.bnk") )
			{
				theSound.SoundLoadBank( "magic_ciri.bnk", true );
			}
			
			thePlayer.RaiseForceEvent( 'AttackEndAUX' );
			thePlayer.RaiseForceEvent( 'AttackInterrupt' );
			thePlayer.OnCombatActionEnd();
			//thePlayer.ActionCancelAll();
			thePlayer.OnCombatActionEndComplete();
			thePlayer.RaiseForceEvent('ForceIdle');
			
			thePlayer.BlockAllActions( 'Spells_new_roll', true, actionBlockingExceptions );
			execute_rolling();
		//}
		//else
		//{
		//	parent.GotoState( 'Vigil_Dreaming' );
		//}
	
	}

	private entry function execute_rolling()
	{
		parent.LockEntryFunction(true);
		
		parent.can_interrupt_newroll = false;
		
		GetMagicVigil().set_is_in_custom_anim ( true );
		register_cancel_input_spells();
		parent.can_interrupt = true;
		
		thePlayer.PlayEffect('him_smoke_new_roll');
		parent.create_new_roll_body_trails( true );
		parent.create_new_roll_body_trails( false );
		
		dodgeLength = 6.5f;
		dodge_time = 0.7;
		
		rawDodgeHeading = GetRawDodgeHeading_spells();
		predictedDodgePos = VecFromHeading( rawDodgeHeading ) * dodgeLength + thePlayer.GetWorldPosition();
	
		thePlayer.SetImmortalityMode( AIM_Invulnerable, AIC_Combat );
		thePlayer.SetCanPlayHitAnim(false);
		thePlayer.AddBuffImmunity_AllNegative('spells_new_roll', true);
		thePlayer.EnableCharacterCollisions(false);
	
		thePlayer.GetRootAnimatedComponent().SetUseExtractedMotion(false);
		parent.sett.blendIn = 0.05f;
		parent.sett.blendOut = 0.5f;
		thePlayer.GetRootAnimatedComponent().PlaySlotAnimationAsync( 'man_geralt_sword_dodge_forward2_4m', 'PLAYER_SLOT', parent.sett );
		
		//man_geralt_sword_repel_lp_bash_edit
		//man_geralt_sword_dodge1_left_4m
		//man_geralt_sword_dodge_left_350m_90deg
		//man_geralt_sword_dodge_forward2_4m
		//man_geralt_sword_dodge_back_350m
		
		movementAdjustor = thePlayer.GetMovingAgentComponent().GetMovementAdjustor();
		movementAdjustor.CancelAll();
		
		ticket = movementAdjustor.CreateNewRequest( 'new_roll_sliding_spell_slide' );
		movementAdjustor.AdjustmentDuration(ticket, dodge_time / thePlayer.GetAnimationTimeMultiplier() );
		movementAdjustor.SlideTo( ticket, predictedDodgePos );
		if ( thePlayer.GetTarget() )
		{
			movementAdjustor.RotateTowards( ticket, thePlayer.GetTarget() );
		}
		else
		{
			movementAdjustor.RotateTo( ticket, rawDodgeHeading + 180 );
		}
		
		
		/*
		ticket = movementAdjustor.CreateNewRequest( 'new_roll_sliding_spell_rotate' );
		movementAdjustor.AdjustmentDuration(ticket, dodge_time * 0.5 / thePlayer.GetAnimationTimeMultiplier() );
		movementAdjustor.RotateTo( ticket, rawDodgeHeading );
	
		Sleep ( dodge_time * 0.5 / thePlayer.GetAnimationTimeMultiplier() );
	
		ticket = movementAdjustor.GetRequest( 'new_roll_sliding_spell_rotate' );
		movementAdjustor.Cancel( ticket );
		ticket = movementAdjustor.CreateNewRequest( 'new_roll_sliding_spell_rotate' );
		movementAdjustor.AdjustmentDuration(ticket, dodge_time * 0.5 / thePlayer.GetAnimationTimeMultiplier() );
		movementAdjustor.RotateTowards( ticket, thePlayer.GetTarget() );
		
		Sleep ( dodge_time * 0.5 / thePlayer.GetAnimationTimeMultiplier() );
		*/
	
		Sleep ( dodge_time * 0.5 / thePlayer.GetAnimationTimeMultiplier() );
		parent.can_interrupt_newroll = true;
		Sleep ( dodge_time * 0.5 / thePlayer.GetAnimationTimeMultiplier() );
	
		parent.cancel_new_roll();
	}
	
	function GetRawDodgeHeading_spells() : float
	{
		var heading 				: float;
		var evadeTarget 			: CActor;
		
		/*
		if ( thePlayer.IsHardLockEnabled() && thePlayer.GetTarget() )
			evadeTarget = thePlayer.GetTarget();
		else
		{
			thePlayer.FindMoveTarget();
			evadeTarget = thePlayer.moveTarget;		
		}
		
		
		if ( wasLockedToTarget )
		{
			if ( dodgeDirection == PED_Forward  )
				heading = VecHeading( evadeTargetPos - thePlayer.GetWorldPosition() );
			else if ( dodgeDirection == PED_Left )
				heading = VecHeading( evadeTargetPos - thePlayer.GetWorldPosition() ) + 90;
			else if ( dodgeDirection == PED_Right )
				heading = VecHeading( evadeTargetPos - thePlayer.GetWorldPosition() ) - 90;
			else
				heading = VecHeading( evadeTargetPos - thePlayer.GetWorldPosition() ) - 180;
		}
		else
		{
			
			if ( thePlayer.lAxisReleasedAfterCounterNoCA )
				heading = thePlayer.GetHeading() + 180;
			else
				heading = thePlayer.rawPlayerHeading;
			
			if ( thePlayer.lAxisReleasedAfterCounterNoCA && evadeTarget )
				heading = VecHeading( thePlayer.GetWorldPosition() - evadeTarget.GetWorldPosition() );
				
				
		}
		*/
		/*
		if ( thePlayer.IsHardLockEnabled() && thePlayer.GetTarget() )
		{
			evadeTarget = thePlayer.GetTarget();
			heading = VecHeading( thePlayer.GetWorldPosition() - evadeTarget.GetWorldPosition() );
		}
		else
		*/
		
		if ( theInput.GetActionValue('GI_AxisLeftY') !=0 || theInput.GetActionValue('GI_AxisLeftX') !=0 )
		{
			heading = thePlayer.rawPlayerHeading;
		}
		else
		{
			heading = thePlayer.GetHeading() + 180;
		}
		
		
		return heading;
	}	
}

