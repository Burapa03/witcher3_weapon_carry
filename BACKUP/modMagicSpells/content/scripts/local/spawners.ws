function spells_checkRes( arr : array<CEntityTemplate>, str : string ) : bool
{
	var i : int;
	
	Log("Spells: Cheking Resources: " + str );
	Log("Spells: Cheking Resources: -------------------------------------" );
	for( i = 0; i < arr.Size(); i += 1 )
	{
		//Log("Spells: Cheking Resources: " + arr[i] );
		if ( arr[i] )
		{
			//Log("Spells: Cheking Resources: confirmed " + arr[i] );
		}
		else
		{
			Log("Spells: Cheking Resources: NOT-confirmed " + arr[i] );
			return false;
		}
	}
	Log("Spells: Cheking Resources: -------------------------------------" );
	
	return true;
}

statemachine class FireGnosisSpellsSpawner
{
	var	fire_gnosis_trap 								,
		fire_gnosis					 			 	,
		fire_gnosis_dummy_projectile  			 	,
		fire_gnosis_fireball 							,			
		fire_gnosis_stream_collision  			 	,
		fire_gnosis_firefly 			 			 	: CEntityTemplate; var resources : array<CEntityTemplate>; var soundsArray : array<string>; var timeCreation : float; var i : int; var fin : bool;

	function init()
	{
		Log("Spells: FireGnosisSpellsSpawner init " );
		
		fin = false; GotoState('FireGnosisSpellsSpawner_state');
	}
	
	function endState()
	{
		Log("Spells: " + this + ": Creation time = " + ( theGame.GetEngineTimeAsSeconds() - timeCreation ) ); /*spells_checkRes( resources, (string)this );*/ fin = true;
	}
}
state FireGnosisSpellsSpawner_state in FireGnosisSpellsSpawner
{

	
	event OnEnterState( prevStateName : name )
	{
		Log("Spells: FireGnosisSpellsSpawner_state "  );
		parent.timeCreation = theGame.GetEngineTimeAsSeconds();	process();
	}
	entry function process()
	{
		parent.soundsArray.PushBack("magic_sorceress.bnk");
		
		parent.fire_gnosis_trap 					= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\fire_gnosis_trap.w2ent", true );
		parent.resources.PushBack(parent.fire_gnosis_trap);
		parent.fire_gnosis 						= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\fire_gnosis.w2ent", true );
		parent.resources.PushBack(parent.fire_gnosis);
		parent.fire_gnosis_dummy_projectile 	= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\fire_gnosis_dummy_projectile.w2ent", true );
		parent.resources.PushBack(parent.fire_gnosis_dummy_projectile);
		parent.fire_gnosis_fireball 				= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\fire_gnosis_fireball.w2ent", true );
		parent.resources.PushBack(parent.fire_gnosis_fireball);
		parent.fire_gnosis_stream_collision 	= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\fire_gnosis_stream_collision.w2ent", true );
		parent.resources.PushBack(parent.fire_gnosis_stream_collision);
		parent.fire_gnosis_firefly 				= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\fire_gnosis_firefly.w2ent", true );
		parent.resources.PushBack(parent.fire_gnosis_firefly);

		for( parent.i = 0; parent.i < parent.soundsArray.Size(); parent.i += 1 )
		{
			if ( !theSound.SoundIsBankLoaded( parent.soundsArray[parent.i] ) )
			{
				theSound.SoundLoadBank( parent.soundsArray[parent.i], true );
			}
		}
		
		parent.endState();
	}
}




statemachine class EnergySpellsSpawner
{
	var	energy_area 									,
		energy 										,	
		energy_dummy_projectile 					    ,
		spells_energy_effects 						,
		energy_stream_collision 					    ,
		energy_body_electricity 					    ,
		spells_body_electricity						,
		electro_mine									,
		soceress_arcane_missile						,
		energy_sword_glow								,
		spells_energy_sword							,
		energy_sword_hit								,
		spells_body_glow								: CEntityTemplate; var resources : array<CEntityTemplate>; var soundsArray : array<string>; var timeCreation : float; var i : int; var fin : bool;

	function init()
	{
		Log("Spells: EnergySpellsSpawner init " );
	
		fin = false; GotoState('EnergySpellsSpawner_state');
	}
	
	function endState()
	{
		Log("Spells: " + this + ": Creation time = " + ( theGame.GetEngineTimeAsSeconds() - timeCreation ) ); /*spells_checkRes( resources, (string)this );*/ fin = true;
	}
}
state EnergySpellsSpawner_state in EnergySpellsSpawner
{

	event OnEnterState( prevStateName : name )
	{
		Log("Spells: EnergySpellsSpawner_state "  );
		parent.timeCreation = theGame.GetEngineTimeAsSeconds();	process();
	}
	entry function process()
	{
		parent.soundsArray.PushBack("amb_dyn_bob_electric_cage.bnk");
		parent.soundsArray.PushBack("magic_keira.bnk");
		parent.soundsArray.PushBack("magic_sorceress.bnk");
		parent.soundsArray.PushBack("ep2_setbonus_gryphon.bnk");
		parent.soundsArray.PushBack("monster_cloud_giant.bnk");
		
		parent.energy_area 						= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\energy_area.w2ent", true );
		parent.resources.PushBack(parent.energy_area);
		parent.energy 								= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\energy.w2ent", true );
		parent.resources.PushBack(parent.energy);
		parent.energy_dummy_projectile 			= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\energy_dummy_projectile.w2ent", true );
		parent.resources.PushBack(parent.energy_dummy_projectile);
		parent.energy_stream_collision 			= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\energy_stream_collision.w2ent", true );
		parent.resources.PushBack(parent.energy_stream_collision);
		parent.energy_body_electricity 			= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\energy_body_electricity.w2ent", true );
		parent.resources.PushBack(parent.energy_body_electricity);
		parent.electro_mine 						= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\manual_aiming\mines\electro_mine.w2ent", true );
		parent.resources.PushBack(parent.electro_mine);
		parent.soceress_arcane_missile 			= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\manual_aiming\mines\soceress_arcane_missile.w2ent", true );
		parent.resources.PushBack(parent.soceress_arcane_missile);
		parent.energy_sword_glow 				= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\energy_sword_glow.w2ent", true );
		parent.resources.PushBack(parent.energy_sword_glow);



		parent.spells_body_electricity 			= (CEntityTemplate)LoadResourceAsync( 'spells_body_electricity' );
		parent.resources.PushBack(parent.spells_body_electricity);
		parent.spells_body_glow 					= (CEntityTemplate)LoadResourceAsync( 'spells_body_glow' );
		parent.resources.PushBack(parent.spells_body_glow);
		parent.spells_energy_effects 			= (CEntityTemplate)LoadResourceAsync( 'spells_energy_effects' );
		parent.resources.PushBack(parent.spells_energy_effects);
		parent.spells_energy_sword 				= (CEntityTemplate)LoadResourceAsync( 'spells_energy_sword' );
		parent.resources.PushBack(parent.spells_energy_sword);
		parent.energy_sword_hit 					= (CEntityTemplate)LoadResourceAsync( 'energy_sword_hit' );
		parent.resources.PushBack(parent.energy_sword_hit);
		
		
		
		for( parent.i = 0; parent.i < parent.soundsArray.Size(); parent.i += 1 )
		{
			if ( !theSound.SoundIsBankLoaded( parent.soundsArray[parent.i] ) )
			{
				theSound.SoundLoadBank( parent.soundsArray[parent.i], true );
			}
		}
		
		parent.endState();
	}
}

statemachine class ScrollofBeautySpawner
{
	var	bow_of_ardat 			          				,
		scroll_of_beauty_effects        				, 
		scroll_of_beauty_throwable        			, 
		camera_cust 			          				,
		scroll_of_beauty_arena         				,
		yrden_vacuum									,
		fire_mine										,
		fireentity_effects							: CEntityTemplate; var resources : array<CEntityTemplate>; var soundsArray : array<string>; var timeCreation : float; var i : int; var fin : bool;

	function init()
	{
		Log("Spells: ScrollofBeautySpawner init " );
	
		fin = false; GotoState('ScrollofBeautySpawner_state');
	}
	
	function endState()
	{
		Log("Spells: " + this + ": Creation time = " + ( theGame.GetEngineTimeAsSeconds() - timeCreation ) ); /*spells_checkRes( resources, (string)this );*/ fin = true;
	}
}
state ScrollofBeautySpawner_state in ScrollofBeautySpawner
{

	event OnEnterState( prevStateName : name )
	{
		Log("Spells: ScrollofBeautySpawner_state "  );
		parent.timeCreation = theGame.GetEngineTimeAsSeconds();	process();
	}
	entry function process()
	{
		parent.soundsArray.PushBack("magic_yennefer.bnk");
		parent.soundsArray.PushBack("magic_ciri.bnk");
		parent.soundsArray.PushBack("monster_golem_dao.bnk");
		parent.soundsArray.PushBack("qu_ep1_601.bnk");
		parent.soundsArray.PushBack("magic_man_mage.bnk");
		parent.soundsArray.PushBack("monster_dracolizard.bnk");
		parent.soundsArray.PushBack("ep2_mutations_09.bnk");
		
		parent.bow_of_ardat 						= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\ardat_bow\bow_of_ardat.w2ent", true );
		parent.resources.PushBack(parent.bow_of_ardat);
		parent.scroll_of_beauty_effects 		= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\scroll_of_beauty_effects.w2ent", true );
		parent.resources.PushBack(parent.scroll_of_beauty_effects);
		parent.scroll_of_beauty_throwable 		= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\scroll_of_beauty_throwable.w2ent", true );
		parent.resources.PushBack(parent.scroll_of_beauty_throwable);
		parent.camera_cust 						= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\camera_cust.w2ent", true );
		parent.resources.PushBack(parent.camera_cust);
		parent.scroll_of_beauty_arena 			= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\scroll_of_beauty_arena.w2ent", true );
		parent.resources.PushBack(parent.scroll_of_beauty_arena);
		parent.yrden_vacuum 						= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\ardat_bow\yrden_vacuum.w2ent", true );
		parent.resources.PushBack(parent.yrden_vacuum);
		parent.fire_mine 						= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\manual_aiming\mines\fire_mine.w2ent", true );
		parent.resources.PushBack(parent.fire_mine);



		parent.fireentity_effects 			= (CEntityTemplate)LoadResourceAsync( 'fireentity_effects' );
		parent.resources.PushBack(parent.fireentity_effects);
		
		for( parent.i = 0; parent.i < parent.soundsArray.Size(); parent.i += 1 )
		{
			if ( !theSound.SoundIsBankLoaded( parent.soundsArray[parent.i] ) )
			{
				theSound.SoundLoadBank( parent.soundsArray[parent.i], true );
			}
		}
		
		parent.endState();
	}
}




statemachine class TransferenceSpawner
{
	var	camera_cust 									,
		transference_vortex 							,
		transference_spell 							,
		spells_portal 									: CEntityTemplate; var resources : array<CEntityTemplate>; var soundsArray : array<string>; var timeCreation : float; var i : int; var fin : bool;

	function init()
	{
		Log("Spells: TransferenceSpawner init " );
	
		fin = false; GotoState('TransferenceSpawner_state');
	}
	
	function endState()
	{
		Log("Spells: " + this + ": Creation time = " + ( theGame.GetEngineTimeAsSeconds() - timeCreation ) ); /*spells_checkRes( resources, (string)this );*/ fin = true;
	}
}
state TransferenceSpawner_state in TransferenceSpawner
{

	event OnEnterState( prevStateName : name )
	{
		Log("Spells: TransferenceSpawner_state "  );
		parent.timeCreation = theGame.GetEngineTimeAsSeconds();	process();
	}
	entry function process()
	{
		parent.soundsArray.PushBack("magic_yennefer.bnk");
		parent.soundsArray.PushBack("monster_dettlaff_vampire.bnk");
		parent.soundsArray.PushBack("monster_wraith.bnk");
		
		parent.camera_cust 						= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\camera_cust.w2ent", true );
		parent.resources.PushBack(parent.camera_cust);
		parent.transference_vortex 				= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\effects\transference_vortex.w2ent", true );
		parent.resources.PushBack(parent.transference_vortex);

		parent.transference_spell 			= (CEntityTemplate)LoadResourceAsync( 'transference_spell' );
		parent.resources.PushBack(parent.transference_spell);
		parent.spells_portal 					= (CEntityTemplate)LoadResourceAsync( 'spells_portal' );
		parent.resources.PushBack(parent.spells_portal);
		
		for( parent.i = 0; parent.i < parent.soundsArray.Size(); parent.i += 1 )
		{
			if ( !theSound.SoundIsBankLoaded( parent.soundsArray[parent.i] ) )
			{
				theSound.SoundLoadBank( parent.soundsArray[parent.i], true );
			}
		}
		
		parent.endState();
	}
}



statemachine class GreatSwampSpellsSpawner
{
	var	great_swamp_sword 							,
		great_swamp_trap 								,
		great_swamp 									,
		great_swamp_dummy_projectile					,
		great_swamp_venom_projectile					,
		great_swamp_poison_area						,
		great_swamp_stream_collision					: CEntityTemplate; var resources : array<CEntityTemplate>; var soundsArray : array<string>; var timeCreation : float; var i : int; var fin : bool;

	function init()
	{
		Log("Spells: EnergySpellsSpawner init " );
	
		fin = false; GotoState('GreatSwampSpellsSpawner_state');
	}
	
	function endState()
	{
		Log("Spells: " + this + ": Creation time = " + ( theGame.GetEngineTimeAsSeconds() - timeCreation ) ); /*spells_checkRes( resources, (string)this );*/ fin = true;
	}
}
state GreatSwampSpellsSpawner_state in GreatSwampSpellsSpawner
{

	event OnEnterState( prevStateName : name )
	{
		Log("Spells: GreatSwampSpellsSpawner state "  );
		parent.timeCreation = theGame.GetEngineTimeAsSeconds();	process();
	}
	entry function process()
	{
		parent.soundsArray.PushBack("monster_golem_dao.bnk");
		parent.soundsArray.PushBack("magic_sorceress.bnk");
		parent.soundsArray.PushBack("monster_scolopendromorph.bnk");
		
		parent.great_swamp_sword 					= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\effects\great_swamp_sword.w2ent", true );
		parent.resources.PushBack(parent.great_swamp_sword);
		parent.great_swamp_trap 						= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\great_swamp_trap.w2ent", true );
		parent.resources.PushBack(parent.great_swamp_trap);
		parent.great_swamp 							= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\great_swamp.w2ent", true );
		parent.resources.PushBack(parent.great_swamp);
		parent.great_swamp_dummy_projectile 		= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\great_swamp_dummy_projectile.w2ent", true );
		parent.resources.PushBack(parent.great_swamp_dummy_projectile);
		parent.great_swamp_venom_projectile 		= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\great_swamp_venom_projectile.w2ent", true );
		parent.resources.PushBack(parent.great_swamp_venom_projectile);
		parent.great_swamp_stream_collision 		= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\great_swamp_stream_collision.w2ent", true );
		parent.resources.PushBack(parent.great_swamp_stream_collision);
		parent.great_swamp_poison_area 				= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\great_swamp_poison_area.w2ent", true );
		parent.resources.PushBack(parent.great_swamp_poison_area);


		for( parent.i = 0; parent.i < parent.soundsArray.Size(); parent.i += 1 )
		{
			if ( !theSound.SoundIsBankLoaded( parent.soundsArray[parent.i] ) )
			{
				theSound.SoundLoadBank( parent.soundsArray[parent.i], true );
			}
		}
		
		parent.endState();
	}
}


statemachine class TomeOfCarryingSpawner
{
	var	carrying_light_source 	    				,
		special_power_place 		    				,
		vigil_seeker									,
		carrying_items_clue
		: CEntityTemplate; var resources : array<CEntityTemplate>; var soundsArray : array<string>; var timeCreation : float; var i : int; var fin : bool;

	function init()
	{
		Log("Spells: TomeOfCarryingSpawner init " );
	
		fin = false; GotoState('TomeOfCarryingSpawner_state');
	}
	
	function endState()
	{
		Log("Spells: " + this + ": Creation time = " + ( theGame.GetEngineTimeAsSeconds() - timeCreation ) ); /*spells_checkRes( resources, (string)this );*/ fin = true;
	}
}
state TomeOfCarryingSpawner_state in TomeOfCarryingSpawner
{

	event OnEnterState( prevStateName : name )
	{
		Log("Spells: TomeOfCarryingSpawner state "  );
		parent.timeCreation = theGame.GetEngineTimeAsSeconds();	process();
	}
	entry function process()
	{
		parent.soundsArray.PushBack("magic_yennefer.bnk");
		
		parent.carrying_light_source 				= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\carrying_light_source.w2ent", true );
		parent.resources.PushBack(parent.carrying_light_source);
		parent.special_power_place 					= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\special_power_place.w2ent", true );
		parent.resources.PushBack(parent.special_power_place);
		parent.carrying_items_clue 					= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\carrying_items_clue.w2ent", true );
		parent.resources.PushBack(parent.carrying_items_clue);
		parent.vigil_seeker 							= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\scattering\vigil_seeker.w2ent", true );
		parent.resources.PushBack(parent.vigil_seeker);
		
		
		for( parent.i = 0; parent.i < parent.soundsArray.Size(); parent.i += 1 )
		{
			if ( !theSound.SoundIsBankLoaded( parent.soundsArray[parent.i] ) )
			{
				theSound.SoundLoadBank( parent.soundsArray[parent.i], true );
			}
		}
		
		parent.endState();
	}
}


statemachine class PermafrostSpellsSpawner
{
	var	permafrost_ice_pillar_mesh 	     			,
		permafrost_trap 				     			,
		permafrost 					     			,
		permafrost_dummy_projectile 	     			,
		permafrost_icespear 			     			,
		permafrost_stream_collision 	     			,
		permafrost_effects 			     			: CEntityTemplate; var resources : array<CEntityTemplate>; var soundsArray : array<string>; var timeCreation : float; var i : int; var fin : bool;

	function init()
	{
		Log("Spells: EnergySpellsSpawner init " );
	
		fin = false; GotoState('PermafrostSpellsSpawner_state');
	}
	
	function endState()
	{
		Log("Spells: " + this + ": Creation time = " + ( theGame.GetEngineTimeAsSeconds() - timeCreation ) ); /*spells_checkRes( resources, (string)this );*/ fin = true;
	}
}
state PermafrostSpellsSpawner_state in PermafrostSpellsSpawner
{

	event OnEnterState( prevStateName : name )
	{
		Log("Spells: PermafrostSpellsSpawner state "  );
		parent.timeCreation = theGame.GetEngineTimeAsSeconds();	process();
	}
	entry function process()
	{
		parent.soundsArray.PushBack("magic_yennefer.bnk");
		
		parent.soundsArray.PushBack("magic_caranthil.bnk");
		parent.soundsArray.PushBack("ep2_mutations_06.bnk");
		parent.soundsArray.PushBack("magic_sorceress.bnk");
		
		parent.permafrost_ice_pillar_mesh 			= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\effects\permafrost_ice_pillar_mesh.w2ent", true );
		parent.resources.PushBack(parent.permafrost_ice_pillar_mesh);
		parent.permafrost_trap 						= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\permafrost_trap.w2ent", true );
		parent.resources.PushBack(parent.permafrost_trap);
		parent.permafrost 							= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\permafrost.w2ent", true );
		parent.resources.PushBack(parent.permafrost);
		parent.permafrost_dummy_projectile 			= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\permafrost_dummy_projectile.w2ent", true );
		parent.resources.PushBack(parent.permafrost_dummy_projectile);
		parent.permafrost_icespear 					= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\permafrost_icespear.w2ent", true );
		parent.resources.PushBack(parent.permafrost_icespear);
		parent.permafrost_stream_collision 			= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\permafrost_stream_collision.w2ent", true );
		parent.resources.PushBack(parent.permafrost_stream_collision);

		parent.permafrost_effects 					= (CEntityTemplate)LoadResourceAsync( 'permafrost_effects' );
		parent.resources.PushBack(parent.permafrost_effects);
		
		for( parent.i = 0; parent.i < parent.soundsArray.Size(); parent.i += 1 )
		{
			if ( !theSound.SoundIsBankLoaded( parent.soundsArray[parent.i] ) )
			{
				theSound.SoundLoadBank( parent.soundsArray[parent.i], true );
			}
		}
		
		parent.endState();
	}
}


statemachine class ForestWitchSpellsSpawner
{
	var	portal_for_golems 	    					,
		forest_witch_cone 	    					,
		forest_witch_root 	    					,
		forest_witch_rootstrain						,
		panther 				    					: CEntityTemplate; var resources : array<CEntityTemplate>; var soundsArray : array<string>; var timeCreation : float; var i : int; var fin : bool;

	function init()
	{
		Log("Spells: EnergySpellsSpawner init " );
	
		fin = false; GotoState('ForestWitchSpellsSpawner_state');
	}
	
	function endState()
	{
		Log("Spells: " + this + ": Creation time = " + ( theGame.GetEngineTimeAsSeconds() - timeCreation ) ); /*spells_checkRes( resources, (string)this );*/ fin = true;
	}
}
state ForestWitchSpellsSpawner_state in ForestWitchSpellsSpawner
{

	event OnEnterState( prevStateName : name )
	{
		Log("Spells: ForestWitchSpellsSpawner state "  );
		parent.timeCreation = theGame.GetEngineTimeAsSeconds();	process();
	}
	entry function process()
	{
		parent.soundsArray.PushBack("magic_yennefer.bnk");
		parent.soundsArray.PushBack("magic_caranthil.bnk");
		parent.soundsArray.PushBack("ep2_mutations_06.bnk");
		parent.soundsArray.PushBack("magic_sorceress.bnk");
		parent.soundsArray.PushBack("magic_yennefer.bnk");
		parent.soundsArray.PushBack("monster_archespor_bulb.bnk");
		parent.soundsArray.PushBack("monster_lessun.bnk");
		
		parent.portal_for_golems 					= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\portal_for_golems.w2ent", true );
		parent.resources.PushBack(parent.portal_for_golems);
		parent.forest_witch_cone 					= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\forest_witch_cone.w2ent", true );
		parent.resources.PushBack(parent.forest_witch_cone);
		parent.forest_witch_root 					= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\forest_witch_root.w2ent", true );
		parent.resources.PushBack(parent.forest_witch_root);
		parent.forest_witch_rootstrain 				= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\forest_witch_rootstrain.w2ent", true );
		parent.resources.PushBack(parent.forest_witch_rootstrain);
		

		parent.panther 								= (CEntityTemplate)LoadResourceAsync( 'panther' );
		parent.resources.PushBack(parent.panther);
		
		for( parent.i = 0; parent.i < parent.soundsArray.Size(); parent.i += 1 )
		{
			if ( !theSound.SoundIsBankLoaded( parent.soundsArray[parent.i] ) )
			{
				theSound.SoundLoadBank( parent.soundsArray[parent.i], true );
			}
		}
		
		parent.endState();
	}
}

statemachine class IceEntitySpellsSpawner
{
	var	portal_for_golems 	      					,
		iceentity_iceline 	      					,
		iceentity_bolt 		      					,
		iceentity_effects 	      					,
		ice_golem 				      					: CEntityTemplate; var resources : array<CEntityTemplate>; var soundsArray : array<string>; var timeCreation : float; var i : int; var fin : bool;

	function init()
	{
		Log("Spells: EnergySpellsSpawner init " );
	
		fin = false; GotoState('IceEntitySpellsSpawner_state');
	}
	
	function endState()
	{
		Log("Spells: " + this + ": Creation time = " + ( theGame.GetEngineTimeAsSeconds() - timeCreation ) ); /*spells_checkRes( resources, (string)this );*/ fin = true;
	}
}
state IceEntitySpellsSpawner_state in IceEntitySpellsSpawner
{

	event OnEnterState( prevStateName : name )
	{
		Log("Spells: IceEntitySpellsSpawner state "  );
		parent.timeCreation = theGame.GetEngineTimeAsSeconds();	process();
	}
	entry function process()
	{
		parent.soundsArray.PushBack("magic_eredin.bnk");
		parent.soundsArray.PushBack("monster_golem_dao.bnk");
		parent.soundsArray.PushBack("monster_golem_ice.bnk");
		parent.soundsArray.PushBack("ep2_mutations_02.bnk");
		parent.soundsArray.PushBack("ep2_mutations_09.bnk");
		
		
		parent.portal_for_golems 					= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\portal_for_golems.w2ent", true );
		parent.resources.PushBack(parent.portal_for_golems);
		parent.iceentity_iceline 					= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\iceentity_iceline.w2ent", true );
		parent.resources.PushBack(parent.iceentity_iceline);
		parent.iceentity_bolt 						= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\iceentity_bolt.w2ent", true );
		parent.resources.PushBack(parent.iceentity_bolt);

		parent.iceentity_effects 					= (CEntityTemplate)LoadResourceAsync( 'iceentity_effects' );
		parent.resources.PushBack(parent.iceentity_effects);
		parent.ice_golem 								= (CEntityTemplate)LoadResourceAsync( 'ice_golem' );
		parent.resources.PushBack(parent.ice_golem);
		
		for( parent.i = 0; parent.i < parent.soundsArray.Size(); parent.i += 1 )
		{
			if ( !theSound.SoundIsBankLoaded( parent.soundsArray[parent.i] ) )
			{
				theSound.SoundLoadBank( parent.soundsArray[parent.i], true );
			}
		}
		
		parent.endState();
	}
}


statemachine class RockWatcherSpellsSpawner
{
	var	portal_for_golems 							,
	    rockwatcher_pillar 							,
	    rockwatcher_stoneline 						,
	    rockwatcher_stone_proj 						,
	    rockwatcher_effects 							,
	    dao 											: CEntityTemplate; var resources : array<CEntityTemplate>; var soundsArray : array<string>; var timeCreation : float; var i : int; var fin : bool;

	function init()
	{
		Log("Spells: EnergySpellsSpawner init " );
	
		fin = false; GotoState('RockWatcherSpellsSpawner_state');
	}
	
	function endState()
	{
		Log("Spells: " + this + ": Creation time = " + ( theGame.GetEngineTimeAsSeconds() - timeCreation ) ); /*spells_checkRes( resources, (string)this );*/ fin = true;
	}
}
state RockWatcherSpellsSpawner_state in RockWatcherSpellsSpawner
{

	event OnEnterState( prevStateName : name )
	{
		Log("Spells: RockWatcherSpellsSpawner state "  );
		parent.timeCreation = theGame.GetEngineTimeAsSeconds();	process();
	}
	entry function process()
	{
		parent.soundsArray.PushBack("monster_golem_dao.bnk");
		
		parent.portal_for_golems 					= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\portal_for_golems.w2ent", true );
		parent.resources.PushBack(parent.portal_for_golems);
		parent.rockwatcher_pillar 					= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\rockwatcher_pillar.w2ent", true );
		parent.resources.PushBack(parent.rockwatcher_pillar);
		parent.rockwatcher_stoneline 				= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\rockwatcher_stoneline.w2ent", true );
		parent.resources.PushBack(parent.rockwatcher_stoneline);
		parent.rockwatcher_stone_proj 				= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\rockwatcher_stone_proj.w2ent", true );
		parent.resources.PushBack(parent.rockwatcher_stone_proj);

		parent.rockwatcher_effects 					= (CEntityTemplate)LoadResourceAsync( 'rockwatcher_effects' );
		parent.resources.PushBack(parent.rockwatcher_effects);
		parent.dao 								= (CEntityTemplate)LoadResourceAsync( 'dao' );
		parent.resources.PushBack(parent.dao);
		
		for( parent.i = 0; parent.i < parent.soundsArray.Size(); parent.i += 1 )
		{
			if ( !theSound.SoundIsBankLoaded( parent.soundsArray[parent.i] ) )
			{
				theSound.SoundLoadBank( parent.soundsArray[parent.i], true );
			}
		}
		
		parent.endState();
	}
}


statemachine class GraveWardenSpellsSpawner
{
	var	grave_warden_veil 	                        ,
		grave_warden_effects							,
		grave_warden_veil_effect						,
		grave_warden_veil_sword_effect				,
	    grave_warden 									: CEntityTemplate; var resources : array<CEntityTemplate>; var soundsArray : array<string>; var timeCreation : float; var i : int; var fin : bool;

	function init()
	{
		Log("Spells: EnergySpellsSpawner init " );
	
		fin = false; GotoState('GraveWardenSpellsSpawner_state');
	}
	
	function endState()
	{
		Log("Spells: " + this + ": Creation time = " + ( theGame.GetEngineTimeAsSeconds() - timeCreation ) ); /*spells_checkRes( resources, (string)this );*/ fin = true;
	}
}
state GraveWardenSpellsSpawner_state in GraveWardenSpellsSpawner
{

	event OnEnterState( prevStateName : name )
	{
		Log("Spells: GraveWardenSpellsSpawner state "  );
		parent.timeCreation = theGame.GetEngineTimeAsSeconds();	process();
	}
	entry function process()
	{
		parent.soundsArray.PushBack("monster_golem_dao.bnk");
		parent.soundsArray.PushBack("qu_nml_108.bnk");
		parent.soundsArray.PushBack("magic_keira.bnk");
		parent.soundsArray.PushBack("qu_item_demonic_saddle.bnk");
		
		parent.grave_warden_veil 					= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\grave_warden_veil.w2ent", true );
		parent.resources.PushBack(parent.grave_warden_veil);
		parent.grave_warden 							= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\grave_warden.w2ent", true );
		parent.resources.PushBack(parent.grave_warden);
		parent.grave_warden_effects 					= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\grave_warden_effects.w2ent", true );
		parent.resources.PushBack(parent.grave_warden_effects);
		parent.grave_warden_veil_effect 			= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\grave_warden_veil_effect.w2ent", true );
		parent.resources.PushBack(parent.grave_warden_veil_effect);
		parent.grave_warden_veil_sword_effect 			= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\grave_warden_veil_sword_effect.w2ent", true );
		parent.resources.PushBack(parent.grave_warden_veil_sword_effect);
		
		
		for( parent.i = 0; parent.i < parent.soundsArray.Size(); parent.i += 1 )
		{
			if ( !theSound.SoundIsBankLoaded( parent.soundsArray[parent.i] ) )
			{
				theSound.SoundLoadBank( parent.soundsArray[parent.i], true );
			}
		}
		
		parent.endState();
	}
}


statemachine class FireEntitySpellsSpawner
{
	var	portal_for_golems 	                        ,
	    fireentity_fireline 	                        ,
		fireentity_effects							,
		golem_lvl2__ifryt								,
	    fireentity_projectile                        	: CEntityTemplate; var resources : array<CEntityTemplate>; var soundsArray : array<string>; var timeCreation : float; var i : int; var fin : bool;

	function init()
	{
		Log("Spells: EnergySpellsSpawner init " );
	
		fin = false; GotoState('FireEntitySpellsSpawner_state');
	}
	
	function endState()
	{
		Log("Spells: " + this + ": Creation time = " + ( theGame.GetEngineTimeAsSeconds() - timeCreation ) ); /*spells_checkRes( resources, (string)this );*/ fin = true;
	}
}
state FireEntitySpellsSpawner_state in FireEntitySpellsSpawner
{

	event OnEnterState( prevStateName : name )
	{
		Log("Spells: FireEntitySpellsSpawner state "  );
		parent.timeCreation = theGame.GetEngineTimeAsSeconds();	process();
	}
	entry function process()
	{
		parent.soundsArray.PushBack("monster_golem_ifryt.bnk");
		parent.soundsArray.PushBack("monster_golem_dao.bnk");
		parent.soundsArray.PushBack("monster_dracolizard.bnk");
		
		parent.portal_for_golems 					= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\portal_for_golems.w2ent", true );
		parent.resources.PushBack(parent.portal_for_golems);
		parent.fireentity_fireline 					= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\fireentity_fireline.w2ent", true );
		parent.resources.PushBack(parent.fireentity_fireline);
		parent.fireentity_projectile 				= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\fireentity_projectile.w2ent", true );
		parent.resources.PushBack(parent.fireentity_projectile);
		parent.fireentity_effects 					= (CEntityTemplate)LoadResourceAsync( 'fireentity_effects' );
		parent.resources.PushBack(parent.fireentity_effects);
		parent.golem_lvl2__ifryt 					= (CEntityTemplate)LoadResourceAsync( 'golem_lvl2__ifryt' );
		parent.resources.PushBack(parent.golem_lvl2__ifryt);
		
		for( parent.i = 0; parent.i < parent.soundsArray.Size(); parent.i += 1 )
		{
			if ( !theSound.SoundIsBankLoaded( parent.soundsArray[parent.i] ) )
			{
				theSound.SoundLoadBank( parent.soundsArray[parent.i], true );
			}
		}
		
		parent.endState();
	}
}

statemachine class BlackFireSpellsSpawner
{
	var	black_fire_trap 			            	    ,
	    black_fire_amulet 		            	    ,
	    black_fire_projectile 	            	    ,
	    black_fire_stream_collision            	    ,
	    black_fire_effects 		            	    : CEntityTemplate; var resources : array<CEntityTemplate>; var soundsArray : array<string>; var timeCreation : float; var i : int; var fin : bool;

	function init()
	{
		Log("Spells: EnergySpellsSpawner init " );
	
		fin = false; GotoState('BlackFireSpellsSpawner_state');
	}
	
	function endState()
	{
		Log("Spells: " + this + ": Creation time = " + ( theGame.GetEngineTimeAsSeconds() - timeCreation ) ); /*spells_checkRes( resources, (string)this );*/ fin = true;
	}
}
state BlackFireSpellsSpawner_state in BlackFireSpellsSpawner
{

	event OnEnterState( prevStateName : name )
	{
		Log("Spells: BlackFireSpellsSpawner state "  );
		parent.timeCreation = theGame.GetEngineTimeAsSeconds();	process();
	}
	entry function process()
	{
		parent.soundsArray.PushBack("magic_sorceress.bnk");
		
		parent.black_fire_trap 						= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\black_fire_trap.w2ent", true );
		parent.resources.PushBack(parent.black_fire_trap);
		parent.black_fire_amulet 					= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\black_fire_amulet.w2ent", true );
		parent.resources.PushBack(parent.black_fire_amulet);
		parent.black_fire_projectile 				= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\black_fire_projectile.w2ent", true );
		parent.resources.PushBack(parent.black_fire_projectile);
		parent.black_fire_stream_collision 			= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\black_fire_stream_collision.w2ent", true );
		parent.resources.PushBack(parent.black_fire_stream_collision);

		parent.black_fire_effects 					= (CEntityTemplate)LoadResourceAsync( 'black_fire_effects' );
		parent.resources.PushBack(parent.black_fire_effects);
		
		for( parent.i = 0; parent.i < parent.soundsArray.Size(); parent.i += 1 )
		{
			if ( !theSound.SoundIsBankLoaded( parent.soundsArray[parent.i] ) )
			{
				theSound.SoundLoadBank( parent.soundsArray[parent.i], true );
			}
		}
		
		parent.endState();
	}
}

statemachine class WinterSoulsSpellsSpawner
{
	var	wintersouls 					                ,                                                   
	    wintesouls_blast 				                ,                                                   
	    wintersouls_ice_spikes_blast                	,                                                   
	    wintersouls_tornado 			               	,
		frost_mine										,
		frost_projectile								,
		pc_igni_mines									,
	    wintersouls_stream_collision               	: CEntityTemplate; var resources : array<CEntityTemplate>; var soundsArray : array<string>; var timeCreation : float; var i : int; var fin : bool;                                                

	function init()
	{
		Log("Spells: EnergySpellsSpawner init " );
	
		fin = false; GotoState('WinterSoulsSpellsSpawner_state');
	}
	
	function endState()
	{
		Log("Spells: " + this + ": Creation time = " + ( theGame.GetEngineTimeAsSeconds() - timeCreation ) ); /*spells_checkRes( resources, (string)this );*/ fin = true;
	}
}
state WinterSoulsSpellsSpawner_state in WinterSoulsSpellsSpawner
{

	event OnEnterState( prevStateName : name )
	{
		Log("Spells: WinterSoulsSpellsSpawner state "  );
		parent.timeCreation = theGame.GetEngineTimeAsSeconds();	process();
	}
	entry function process()
	{
		parent.soundsArray.PushBack("magic_sorceress.bnk");
		parent.soundsArray.PushBack("magic_man_mage.bnk");
		parent.soundsArray.PushBack("ep2_mutations_06.bnk");
		
		parent.wintersouls 							= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\wintersouls.w2ent", true );
		parent.resources.PushBack(parent.wintersouls);
		parent.wintesouls_blast 						= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\wintesouls_blast.w2ent", true );
		parent.resources.PushBack(parent.wintesouls_blast);
		parent.wintersouls_ice_spikes_blast 		= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\wintersouls_ice_spikes_blast.w2ent", true );
		parent.resources.PushBack(parent.wintersouls_ice_spikes_blast);
		parent.wintersouls_tornado 					= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\wintersouls_tornado.w2ent", true );
		parent.resources.PushBack(parent.wintersouls_tornado);
		parent.wintersouls_stream_collision 		= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\wintersouls_stream_collision.w2ent", true );
		parent.resources.PushBack(parent.wintersouls_stream_collision);
		parent.frost_mine 							= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\manual_aiming\mines\frost_mine.w2ent", true );
		parent.resources.PushBack(parent.frost_mine);
		parent.frost_projectile 						= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\manual_aiming\projs\frost_projectile.w2ent", true );
		parent.resources.PushBack(parent.frost_projectile);
		parent.pc_igni_mines 							= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\manual_aiming\mines\pc_igni_mines.w2ent", true );
		parent.resources.PushBack(parent.pc_igni_mines);
		
		
		for( parent.i = 0; parent.i < parent.soundsArray.Size(); parent.i += 1 )
		{
			if ( !theSound.SoundIsBankLoaded( parent.soundsArray[parent.i] ) )
			{
				theSound.SoundLoadBank( parent.soundsArray[parent.i], true );
			}
		}
		
		parent.endState();
	}
}


statemachine class QulegPyromancySpawner
{
	var	quileg 										,	
		quileg_blast 									,
		quileg_fire_vortex 							,
		quileg_portal 									,
		quileg_dracolizard_meteor					,
		quileg_stream_collision 						,
		fire_mine										,
		quileg_projectile								,
		quileg_projectile_dummy						,
		dracolizard_fire_projectile					,
		pc_igni_mines
		: CEntityTemplate; var resources : array<CEntityTemplate>; var soundsArray : array<string>; var timeCreation : float; var i : int; var fin : bool;

	function init()
	{
		Log("Spells: EnergySpellsSpawner init " );
	
		fin = false; GotoState('QulegPyromancySpawner_state');
	}
	
	function endState()
	{
		Log("Spells: " + this + ": Creation time = " + ( theGame.GetEngineTimeAsSeconds() - timeCreation ) ); /*spells_checkRes( resources, (string)this );*/ fin = true;
	}
}
state QulegPyromancySpawner_state in QulegPyromancySpawner
{

	event OnEnterState( prevStateName : name )
	{
		Log("Spells: QulegPyromancySpawner state "  );
		parent.timeCreation = theGame.GetEngineTimeAsSeconds();	process();
	}
	entry function process()
	{
		parent.soundsArray.PushBack("ep2_mutations_02.bnk");
		
		parent.quileg 									= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\quileg.w2ent", true );
		parent.resources.PushBack(parent.quileg);
		parent.quileg_blast 							= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\quileg_blast.w2ent", true );
		parent.resources.PushBack(parent.quileg_blast);
		parent.quileg_fire_vortex 					= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\quileg_fire_vortex.w2ent", true );
		parent.resources.PushBack(parent.quileg_fire_vortex);
		parent.quileg_portal 							= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\effects\quileg_portal.w2ent", true );
		parent.resources.PushBack(parent.quileg_portal);
		parent.quileg_dracolizard_meteor 			= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\quileg_dracolizard_meteor.w2ent", true );
		parent.resources.PushBack(parent.quileg_dracolizard_meteor);
		parent.quileg_stream_collision 				= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\quileg_stream_collision.w2ent", true );
		parent.resources.PushBack(parent.quileg_stream_collision);
		parent.fire_mine 								= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\manual_aiming\mines\fire_mine.w2ent", true );
		parent.resources.PushBack(parent.fire_mine);
		parent.quileg_projectile 					= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\manual_aiming\projs\quileg_projectile.w2ent", true );
		parent.resources.PushBack(parent.quileg_projectile);
		parent.quileg_projectile_dummy 				= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\manual_aiming\projs\quileg_projectile_dummy.w2ent", true );
		parent.resources.PushBack(parent.quileg_projectile_dummy);
		parent.dracolizard_fire_projectile 			= (CEntityTemplate)LoadResourceAsync("dlc\bob\data\gameplay\abilities\dracolizard\dracolizard_fire_projectile.w2ent", true );
		parent.resources.PushBack(parent.dracolizard_fire_projectile);
		parent.pc_igni_mines 							= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\manual_aiming\mines\pc_igni_mines.w2ent", true );
		parent.resources.PushBack(parent.pc_igni_mines);
		
		
		for( parent.i = 0; parent.i < parent.soundsArray.Size(); parent.i += 1 )
		{
			if ( !theSound.SoundIsBankLoaded( parent.soundsArray[parent.i] ) )
			{
				theSound.SoundLoadBank( parent.soundsArray[parent.i], true );
			}
		}
		
		parent.endState();
	}
}


statemachine class EyeOfTheStormSpawner
{
	var	eye_of_the_storm_deadtime					,
		eye_of_the_storm								,
		storm_eye										: CEntityTemplate; var resources : array<CEntityTemplate>; var soundsArray : array<string>; var timeCreation : float; var i : int; var fin : bool;

	function init()
	{
		Log("Spells: EnergySpellsSpawner init " );
	
		fin = false; GotoState('EyeOfTheStormSpawner_state');
	}
	
	function endState()
	{
		Log("Spells: " + this + ": Creation time = " + ( theGame.GetEngineTimeAsSeconds() - timeCreation ) ); /*spells_checkRes( resources, (string)this );*/ fin = true;
	}
}
state EyeOfTheStormSpawner_state in EyeOfTheStormSpawner
{

	event OnEnterState( prevStateName : name )
	{
		Log("Spells: EyeOfTheStormSpawner state "  );
		parent.timeCreation = theGame.GetEngineTimeAsSeconds();	process();
	}
	entry function process()
	{
		parent.soundsArray.PushBack("magic_yennefer.bnk");
		parent.soundsArray.PushBack("magic_eredin.bnk");
		parent.soundsArray.PushBack("monster_dettlaff_vampire.bnk");
		parent.soundsArray.PushBack("magic_ciri.bnk");
		
		
		parent.eye_of_the_storm_deadtime 			= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\eye_of_the_storm_deadtime.w2ent", true );
		parent.resources.PushBack(parent.eye_of_the_storm_deadtime);
		parent.eye_of_the_storm 						= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\eye_of_the_storm.w2ent", true );
		parent.resources.PushBack(parent.eye_of_the_storm);
		
		parent.storm_eye 								= (CEntityTemplate)LoadResourceAsync('storm_eye');
		parent.resources.PushBack(parent.storm_eye);
		
		for( parent.i = 0; parent.i < parent.soundsArray.Size(); parent.i += 1 )
		{
			if ( !theSound.SoundIsBankLoaded( parent.soundsArray[parent.i] ) )
			{
				theSound.SoundLoadBank( parent.soundsArray[parent.i], true );
			}
		}
		
		parent.endState();
	}
}

statemachine class AssassinSpellsSpawner
{
	var	assassin_chain 								,
		assassin_tornado 								,
		assassin_execution 							,
		assassin_bolt									,
		assassin_sand_projectile_dummy				,
		assassin_sand_projectile						,
		assassin_chain_link 							: CEntityTemplate; var resources : array<CEntityTemplate>; var soundsArray : array<string>; var timeCreation : float; var i : int; var fin : bool;

	function init()
	{
		Log("Spells: EnergySpellsSpawner init " );
	
		fin = false; GotoState('AssassinSpellsSpawner_state');
	}
	
	function endState()
	{
		Log("Spells: " + this + ": Creation time = " + ( theGame.GetEngineTimeAsSeconds() - timeCreation ) ); /*spells_checkRes( resources, (string)this );*/ fin = true;
	}
}
state AssassinSpellsSpawner_state in AssassinSpellsSpawner
{

	event OnEnterState( prevStateName : name )
	{
		Log("Spells: AssassinSpellsSpawner state "  );
		parent.timeCreation = theGame.GetEngineTimeAsSeconds();	process();
	}
	entry function process()
	{
		parent.soundsArray.PushBack("magic_man_mage.bnk");
		parent.soundsArray.PushBack("qu_nml_108.bnk");
		parent.soundsArray.PushBack("qu_item_demonic_saddle.bnk");
		
		parent.assassin_chain 						= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\assassin_chain.w2ent", true );
		parent.resources.PushBack(parent.assassin_chain);
		parent.assassin_tornado 						= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\assassin_tornado.w2ent", true );
		parent.resources.PushBack(parent.assassin_tornado);
		parent.assassin_execution 					= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\assassin_execution.w2ent", true );
		parent.resources.PushBack(parent.assassin_execution);
		parent.assassin_chain_link 					= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\assassin_chain_link.w2ent", true );
		parent.resources.PushBack(parent.assassin_chain_link);
		parent.assassin_bolt 							= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\manual_aiming\projs\assassin_bolt.w2ent", true );
		parent.resources.PushBack(parent.assassin_bolt);
		parent.assassin_sand_projectile_dummy 		= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\manual_aiming\projs\assassin_sand_projectile_dummy.w2ent", true );
		parent.resources.PushBack(parent.assassin_sand_projectile_dummy);
		parent.assassin_sand_projectile 			= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\manual_aiming\projs\assassin_sand_projectile.w2ent", true );
		parent.resources.PushBack(parent.assassin_sand_projectile);
		
		
		for( parent.i = 0; parent.i < parent.soundsArray.Size(); parent.i += 1 )
		{
			if ( !theSound.SoundIsBankLoaded( parent.soundsArray[parent.i] ) )
			{
				theSound.SoundLoadBank( parent.soundsArray[parent.i], true );
			}
		}
		
		parent.endState();
	}
}

statemachine class BloodMoonSpellsSpawner
{
	var	blood_moon_sword 								,
		blood_moon_cone 								,
		blood_moon_cone2 								,
		blood_moon_form 								,
	    camera_cust 									,
	    blood_moon_sword_rend 						,
		blood_moon_trap								,
		blood_moon_leash								,
		vamp_shed										,
		vamp_shed2										,
		vamp_shed3										,
		vamp_shed4										,
		vamp_shed_fence								,
		blood_moon_dodge								,
		blood_moon_dodge_start_end					,
	    bloodmoon_effects 							: CEntityTemplate; var resources : array<CEntityTemplate>; var soundsArray : array<string>; var timeCreation : float; var i : int; var fin : bool;

	function init()
	{
		Log("Spells: EnergySpellsSpawner init " );
	
		fin = false; GotoState('BloodMoonSpellsSpawner_state');
	}
	
	function endState()
	{
		Log("Spells: " + this + ": Creation time = " + ( theGame.GetEngineTimeAsSeconds() - timeCreation ) ); /*spells_checkRes( resources, (string)this );*/ fin = true;
	}
}
state BloodMoonSpellsSpawner_state in BloodMoonSpellsSpawner
{

	event OnEnterState( prevStateName : name )
	{
		Log("Spells: BloodMoonSpellsSpawner state "  );
		parent.timeCreation = theGame.GetEngineTimeAsSeconds();	process();
	}
	entry function process()
	{
		parent.soundsArray.PushBack("monster_dettlaff_monster.bnk");
		parent.soundsArray.PushBack("magic_yennefer.bnk");
		parent.soundsArray.PushBack("fx_fire.bnk");
		parent.soundsArray.PushBack("monster_golem_ifryt.bnk");
		
		parent.blood_moon_sword 						= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\effects\blood_moon_sword.w2ent", true );
		parent.resources.PushBack(parent.blood_moon_sword);
		parent.blood_moon_cone 						= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\blood_moon_cone.w2ent", true );
		parent.resources.PushBack(parent.blood_moon_cone);
		parent.blood_moon_cone2 						= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\blood_moon_cone2.w2ent", true );
		parent.resources.PushBack(parent.blood_moon_cone2);
		parent.blood_moon_form 						= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\blood_moon_form.w2ent", true );
		parent.resources.PushBack(parent.blood_moon_form);
		parent.camera_cust 							= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\camera_cust.w2ent", true );
		parent.resources.PushBack(parent.camera_cust);
		parent.blood_moon_sword_rend 				= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\effects\blood_moon_sword_rend.w2ent", true );
		parent.resources.PushBack(parent.blood_moon_sword_rend);
		parent.blood_moon_trap 						= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\blood_moon_trap.w2ent", true );
		parent.resources.PushBack(parent.blood_moon_trap);
		parent.blood_moon_leash 						= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\blood_moon_leash.w2ent", true );
		parent.resources.PushBack(parent.blood_moon_leash);
		parent.vamp_shed4 							= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\manual_aiming\vampyr\vamp_shed4.w2ent", true );
		parent.resources.PushBack(parent.vamp_shed4);
		parent.vamp_shed3 							= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\manual_aiming\vampyr\vamp_shed3.w2ent", true );
		parent.resources.PushBack(parent.vamp_shed3);
		parent.vamp_shed2 							= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\manual_aiming\vampyr\vamp_shed2.w2ent", true );
		parent.resources.PushBack(parent.vamp_shed2);
		parent.vamp_shed 								= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\manual_aiming\vampyr\vamp_shed.w2ent", true );
		parent.resources.PushBack(parent.vamp_shed);
		parent.vamp_shed_fence 						= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\manual_aiming\vampyr\vamp_shed_fence.w2ent", true );
		parent.resources.PushBack(parent.vamp_shed_fence);
		parent.blood_moon_dodge 						= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\blood_moon_dodge.w2ent", true );
		parent.resources.PushBack(parent.blood_moon_dodge);
		parent.blood_moon_dodge_start_end 			= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\blood_moon_dodge_start_end.w2ent", true );
		parent.resources.PushBack(parent.blood_moon_dodge_start_end);
		
		

		parent.bloodmoon_effects 					= (CEntityTemplate)LoadResourceAsync( 'bloodmoon_effects' );
		parent.resources.PushBack(parent.bloodmoon_effects);
		
		for( parent.i = 0; parent.i < parent.soundsArray.Size(); parent.i += 1 )
		{
			if ( !theSound.SoundIsBankLoaded( parent.soundsArray[parent.i] ) )
			{
				theSound.SoundLoadBank( parent.soundsArray[parent.i], true );
			}
		}
		
		parent.endState();
	}
}

statemachine class MeteorFireSpawner
{
	var	meteorite_fire_sword 							,
		meteorite_fire 								,
		q403_marker 									,
		meteorite_fire_sword_rend 					,
		meteorite_fire_sword_rend_cone 				: CEntityTemplate; var resources : array<CEntityTemplate>; var soundsArray : array<string>; var timeCreation : float; var i : int; var fin : bool;

	function init()
	{
		Log("Spells: EnergySpellsSpawner init " );
	
		fin = false; GotoState('MeteorFireSpawner_state');
	}
	
	function endState()
	{
		Log("Spells: " + this + ": Creation time = " + ( theGame.GetEngineTimeAsSeconds() - timeCreation ) ); /*spells_checkRes( resources, (string)this );*/ fin = true;
	}
}
state MeteorFireSpawner_state in MeteorFireSpawner
{

	event OnEnterState( prevStateName : name )
	{
		Log("Spells: MeteorFireSpawner state "  );
		parent.timeCreation = theGame.GetEngineTimeAsSeconds();	process();
	}
	entry function process()
	{
		parent.soundsArray.PushBack("fx_fire.bnk");
		parent.soundsArray.PushBack("magic_yennefer.bnk");
		
		parent.meteorite_fire_sword 					= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\effects\meteorite_fire_sword.w2ent", true );
		parent.resources.PushBack(parent.meteorite_fire_sword);
		parent.meteorite_fire 						= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\meteorite_fire.w2ent", true );
		parent.resources.PushBack(parent.meteorite_fire);
		parent.q403_marker 							= (CEntityTemplate)LoadResourceAsync("fx\quest\q403\meteorite\q403_marker.w2ent", true );
		parent.resources.PushBack(parent.q403_marker);
		parent.meteorite_fire_sword_rend 			= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\effects\meteorite_fire_sword_rend.w2ent", true );
		parent.resources.PushBack(parent.meteorite_fire_sword_rend);
		parent.meteorite_fire_sword_rend_cone 		= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\effects\meteorite_fire_sword_rend_cone.w2ent", true );
		parent.resources.PushBack(parent.meteorite_fire_sword_rend_cone);
		
		for( parent.i = 0; parent.i < parent.soundsArray.Size(); parent.i += 1 )
		{
			if ( !theSound.SoundIsBankLoaded( parent.soundsArray[parent.i] ) )
			{
				theSound.SoundLoadBank( parent.soundsArray[parent.i], true );
			}
		}
		
		parent.endState();
	}
}

statemachine class W3MeteorFrostSpellsSpawner
{
	var	meteorite_frost_sword 			            ,
		meteorite_frost 					            ,
		eredin_meteorite_marker 			            ,
		meteorite_frost_sword_rend 		            ,
		meteorite_frost_sword_rend_cone            	: CEntityTemplate; var resources : array<CEntityTemplate>; var soundsArray : array<string>; var timeCreation : float; var i : int; var fin : bool;

	function init()
	{
		Log("Spells: EnergySpellsSpawner init " );
	
		fin = false; GotoState('W3MeteorFrostSpellsSpawner_state');
	}
	
	function endState()
	{
		Log("Spells: " + this + ": Creation time = " + ( theGame.GetEngineTimeAsSeconds() - timeCreation ) ); /*spells_checkRes( resources, (string)this );*/ fin = true;
	}
}
state W3MeteorFrostSpellsSpawner_state in W3MeteorFrostSpellsSpawner
{

	event OnEnterState( prevStateName : name )
	{
		Log("Spells: W3MeteorFrostSpellsSpawner state "  );
		parent.timeCreation = theGame.GetEngineTimeAsSeconds();	process();
	}
	entry function process()
	{
		parent.meteorite_frost_sword 				= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\effects\meteorite_frost_sword.w2ent", true );
		parent.resources.PushBack(parent.meteorite_frost_sword);
		parent.meteorite_frost 						= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\meteorite_frost.w2ent", true );
		parent.resources.PushBack(parent.meteorite_frost);
		parent.eredin_meteorite_marker 				= (CEntityTemplate)LoadResourceAsync("gameplay\abilities\eredin\eredin_meteorite_marker.w2ent", true );
		parent.resources.PushBack(parent.eredin_meteorite_marker);
		parent.meteorite_frost_sword_rend 			= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\effects\meteorite_frost_sword_rend.w2ent", true );
		parent.resources.PushBack(parent.meteorite_frost_sword_rend);
		parent.meteorite_frost_sword_rend_cone 	= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\effects\meteorite_frost_sword_rend_cone.w2ent", true );
		parent.resources.PushBack(parent.meteorite_frost_sword_rend_cone);
		
		for( parent.i = 0; parent.i < parent.soundsArray.Size(); parent.i += 1 )
		{
			if ( !theSound.SoundIsBankLoaded( parent.soundsArray[parent.i] ) )
			{
				theSound.SoundLoadBank( parent.soundsArray[parent.i], true );
			}
		}
		
		parent.endState();
	}
}

statemachine class OldGodsSpellsSpawner
{
	var	old_gods_storm_effect 						,
		old_gods 										,
		old_gods_blast 								,
		energy_body_electricity						,
		old_gods_stream_collision					,
		old_gods_effects								,
		electro_projectile							,
		old_gods_storm								,
		old_gods_sunspear 							: CEntityTemplate; var resources : array<CEntityTemplate>; var soundsArray : array<string>; var timeCreation : float; var i : int; var fin : bool;

	function init()
	{
		Log("Spells: EnergySpellsSpawner init " );
	
		fin = false; GotoState('OldGodsSpellsSpawner_state');
	}
	
	function endState()
	{
		Log("Spells: " + this + ": Creation time = " + ( theGame.GetEngineTimeAsSeconds() - timeCreation ) ); /*spells_checkRes( resources, (string)this );*/ fin = true;
	}
}
state OldGodsSpellsSpawner_state in OldGodsSpellsSpawner
{

	event OnEnterState( prevStateName : name )
	{
		Log("Spells: OldGodsSpellsSpawner state "  );
		parent.timeCreation = theGame.GetEngineTimeAsSeconds();	process();
	}
	entry function process()
	{
		parent.soundsArray.PushBack("magic_sorceress.bnk");
		parent.soundsArray.PushBack("amb_dyn_bob_electric_cage.bnk");
		parent.soundsArray.PushBack("magic_keira.bnk");
		parent.soundsArray.PushBack("magic_man_mage.bnk");
		parent.soundsArray.PushBack("fx_enviro.bnk");
		parent.soundsArray.PushBack("sq_sk_205.bnk");
		parent.soundsArray.PushBack("ep2_mutations_02.bnk");
		parent.soundsArray.PushBack("monster_dettlaff_vampire.bnk");
		
		parent.old_gods_storm_effect 			= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\old_gods_storm_effect.w2ent", true );
		parent.resources.PushBack(parent.old_gods_storm_effect);
		parent.old_gods 							= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\old_gods.w2ent", true );
		parent.resources.PushBack(parent.old_gods);
		parent.old_gods_blast 					= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\old_gods_blast.w2ent", true );
		parent.resources.PushBack(parent.old_gods_blast);
		parent.energy_body_electricity 			= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\energy_body_electricity.w2ent", true );
		parent.resources.PushBack(parent.energy_body_electricity);
		parent.old_gods_stream_collision 		= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\old_gods_stream_collision.w2ent", true );
		parent.resources.PushBack(parent.old_gods_stream_collision);
		parent.old_gods_sunspear 				= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\old_gods_sunspear.w2ent", true );
		parent.resources.PushBack(parent.old_gods_sunspear);
		parent.electro_projectile 				= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\manual_aiming\projs\electro_projectile.w2ent", true );
		parent.resources.PushBack(parent.electro_projectile);
		parent.old_gods_storm 					= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\old_gods_storm.w2ent", true );
		parent.resources.PushBack(parent.old_gods_storm);



		parent.old_gods_effects 					= (CEntityTemplate)LoadResourceAsync( 'old_gods_effects' );
		parent.resources.PushBack(parent.old_gods_effects);
		
		for( parent.i = 0; parent.i < parent.soundsArray.Size(); parent.i += 1 )
		{
			if ( !theSound.SoundIsBankLoaded( parent.soundsArray[parent.i] ) )
			{
				theSound.SoundLoadBank( parent.soundsArray[parent.i], true );
			}
		}
		
		parent.endState();
	}
}


statemachine class IceBlastSpawner
{
	var	ice_blast_sword_0 							,
		ice_blast 										,
		ice_blast_sword_rend 							,
		ice_spikes_large 								: CEntityTemplate; var resources : array<CEntityTemplate>; var soundsArray : array<string>; var timeCreation : float; var i : int; var fin : bool;

	function init()
	{
		Log("Spells: EnergySpellsSpawner init " );
	
		fin = false; GotoState('IceBlastSpawner_state');
	}
	
	function endState()
	{
		Log("Spells: " + this + ": Creation time = " + ( theGame.GetEngineTimeAsSeconds() - timeCreation ) ); /*spells_checkRes( resources, (string)this );*/ fin = true;
	}
}
state IceBlastSpawner_state in IceBlastSpawner
{

	event OnEnterState( prevStateName : name )
	{
		Log("Spells: IceBlastSpawner state "  );
		parent.timeCreation = theGame.GetEngineTimeAsSeconds();	process();
	}
	entry function process()
	{
		parent.soundsArray.PushBack("magic_yennefer.bnk");
		parent.soundsArray.PushBack("magic_sorceress.bnk");
		parent.soundsArray.PushBack("ep2_mutations_02.bnk");
		
		parent.ice_blast_sword_0 				= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\effects\ice_blast_sword_0.w2ent", true );
		parent.resources.PushBack(parent.ice_blast_sword_0);
		parent.ice_blast 							= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\ice_blast.w2ent", true );
		parent.resources.PushBack(parent.ice_blast);
		parent.ice_blast_sword_rend 				= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\effects\ice_blast_sword_rend.w2ent", true );
		parent.resources.PushBack(parent.ice_blast_sword_rend);
		parent.ice_spikes_large 					= (CEntityTemplate)LoadResourceAsync( 'ice_spikes_large' );
		parent.resources.PushBack(parent.ice_spikes_large);
		
		for( parent.i = 0; parent.i < parent.soundsArray.Size(); parent.i += 1 )
		{
			if ( !theSound.SoundIsBankLoaded( parent.soundsArray[parent.i] ) )
			{
				theSound.SoundLoadBank( parent.soundsArray[parent.i], true );
			}
		}
		
		parent.endState();
	}
}

statemachine class ClearHorizonSpellSpawner
{
	var	spiritualblade 								,
		ulacile_tome_sword 							,
		ulacile_tome_sword_rend 						,
		spiritualblade_trails 						,
		spiritualblade_trails_special 				,
		sp_blade_effects 								,
		spiritualblade_blade 							,
		spiritual_blade_projectile 					,
		spiritual_blade_projectile_effect 			,	
		camera_cust 									,
		threadSpell									,
		explosion_dismember_force 			        : CEntityTemplate; var resources : array<CEntityTemplate>; var soundsArray : array<string>; var timeCreation : float; var i : int; var fin : bool;

	function init()
	{
		Log("Spells: EnergySpellsSpawner init " );
	
		fin = false; GotoState('ClearHorizonSpellSpawner_state');
	}
	
	function endState()
	{
		Log("Spells: " + this + ": Creation time = " + ( theGame.GetEngineTimeAsSeconds() - timeCreation ) ); /*spells_checkRes( resources, (string)this );*/ fin = true;
	}
}
state ClearHorizonSpellSpawner_state in ClearHorizonSpellSpawner
{

	event OnEnterState( prevStateName : name )
	{
		Log("Spells: ClearHorizonSpellSpawner state "  );
		parent.timeCreation = theGame.GetEngineTimeAsSeconds();	process();
	}
	entry function process()
	{
		parent.spiritualblade 						= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\additional_combat\spiritual_blade\spiritualblade.w2ent", true );
		parent.resources.PushBack(parent.spiritualblade);
		parent.ulacile_tome_sword 					= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\effects\ulacile_tome_sword.w2ent", true );
		parent.resources.PushBack(parent.ulacile_tome_sword);
		parent.ulacile_tome_sword_rend 				= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\effects\ulacile_tome_sword_rend.w2ent", true );
		parent.resources.PushBack(parent.ulacile_tome_sword_rend);
		parent.spiritualblade_trails 				= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\additional_combat\spiritual_blade\spiritualblade_trails.w2ent", true );
		parent.resources.PushBack(parent.spiritualblade_trails);
		parent.spiritualblade_trails_special 		= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\additional_combat\spiritual_blade\spiritualblade_trails_special.w2ent", true );
		parent.resources.PushBack(parent.spiritualblade_trails_special);
		parent.sp_blade_effects 						= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\additional_combat\spiritual_blade\sp_blade_effects.w2ent", true );
		parent.resources.PushBack(parent.sp_blade_effects);
		parent.spiritualblade_blade 					= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\additional_combat\spiritual_blade\spiritualblade_blade.w2ent", true );
		parent.resources.PushBack(parent.spiritualblade_blade);
		parent.spiritual_blade_projectile 			= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\additional_combat\spiritual_blade\spiritual_blade_projectile.w2ent", true );
		parent.resources.PushBack(parent.spiritual_blade_projectile);
		parent.spiritual_blade_projectile_effect 	= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\additional_combat\spiritual_blade\spiritual_blade_projectile_effect.w2ent", true );
		parent.resources.PushBack(parent.spiritual_blade_projectile_effect);
		parent.camera_cust 							= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\camera_cust.w2ent", true );
		parent.resources.PushBack(parent.camera_cust);
		parent.explosion_dismember_force 			= (CEntityTemplate)LoadResourceAsync( 'explosion_dismember_force' );
		parent.resources.PushBack(parent.explosion_dismember_force);
		
		parent.threadSpell 							= (CEntityTemplate)LoadResourceAsync( 'threadSpell' );
		parent.resources.PushBack(parent.threadSpell);
		
		
		
		for( parent.i = 0; parent.i < parent.soundsArray.Size(); parent.i += 1 )
		{
			if ( !theSound.SoundIsBankLoaded( parent.soundsArray[parent.i] ) )
			{
				theSound.SoundLoadBank( parent.soundsArray[parent.i], true );
			}
		}
		
		parent.endState();
	}
}

statemachine class SwordRingSpellsSpawner
{
	var	soceress_arcane_missile_xbow 				,
		energy_xbow 									,
		rend_n_spells_sword 							,
		heavy_spells_sword_ring 						,
		heavy_spells_sword_ring_proj_yrden 			,
		heavy_spells_sword_ring_proj_quen 			,
		heavy_spells_sword_ring_proj_igni 			,
		heavy_spells_sword_ring_proj_axii 			,
		heavy_spells_sword_ring_proj_aard 			,
		wintersouls 									,
		sword_ring_effects 							,
		sword_ring_yrden_cone_dummy 					,
		great_swamp 									,
		fire_gnosis 									,
		sword_ring_aard_cone_dummy 					,
		sword_standard_effects						,
		sword_ring_small_effects 					: CEntityTemplate; 
	
	var resources : array<CEntityTemplate>; 
	var soundsArray : array<string>; var timeCreation : float; var i : int; var fin : bool;
	
	function init()
	{
		timeCreation = theGame.GetEngineTimeAsSeconds();
	
		Log("Spells: EnergySpellsSpawner init " );
	
		fin = false; GotoState('SwordRingSpellsSpawner_state');
	}
	
	function endState()
	{
		Log("Spells: " + this + ": Creation time = " + ( theGame.GetEngineTimeAsSeconds() - timeCreation ) ); /*spells_checkRes( resources, (string)this );*/ fin = true;
	}
}
state SwordRingSpellsSpawner_state in SwordRingSpellsSpawner
{

	event OnEnterState( prevStateName : name )
	{
		Log("Spells: SwordRingSpellsSpawner_state "  );
		parent.timeCreation = theGame.GetEngineTimeAsSeconds();	process();
	}
	entry function process()
	{
		parent.soundsArray.PushBack("ep2_mutations_06.bnk");
		parent.soundsArray.PushBack("magic_man_mage.bnk");
		parent.soundsArray.PushBack("magic_sorceress.bnk");
		
		parent.soceress_arcane_missile_xbow 				= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\xbow\soceress_arcane_missile_xbow.w2ent", true );
		parent.resources.PushBack(parent.soceress_arcane_missile_xbow);
		parent.energy_xbow 									= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\xbow\energy_xbow.w2ent", true );
		parent.resources.PushBack(parent.energy_xbow);
		parent.rend_n_spells_sword 							= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\sword_ring_lukatiel\rend_n_spells_sword.w2ent", true );
		parent.resources.PushBack(parent.rend_n_spells_sword);
		parent.heavy_spells_sword_ring 						= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\sword_ring_lukatiel\heavy_spells_sword_ring.w2ent", true );
		parent.resources.PushBack(parent.heavy_spells_sword_ring);
		parent.heavy_spells_sword_ring_proj_yrden 			= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\sword_ring_lukatiel\heavy_spells_sword_ring_proj_yrden.w2ent", true );
		parent.resources.PushBack(parent.heavy_spells_sword_ring_proj_yrden);
		parent.heavy_spells_sword_ring_proj_quen 			= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\sword_ring_lukatiel\heavy_spells_sword_ring_proj_quen.w2ent", true );
		parent.resources.PushBack(parent.heavy_spells_sword_ring_proj_quen);
		parent.heavy_spells_sword_ring_proj_igni 			= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\sword_ring_lukatiel\heavy_spells_sword_ring_proj_igni.w2ent", true );
		parent.resources.PushBack(parent.heavy_spells_sword_ring_proj_igni);
		parent.heavy_spells_sword_ring_proj_axii 			= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\sword_ring_lukatiel\heavy_spells_sword_ring_proj_axii.w2ent", true );
		parent.resources.PushBack(parent.heavy_spells_sword_ring_proj_axii);
		parent.heavy_spells_sword_ring_proj_aard 			= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\sword_ring_lukatiel\heavy_spells_sword_ring_proj_aard.w2ent", true );
		parent.resources.PushBack(parent.heavy_spells_sword_ring_proj_aard);
		parent.wintersouls 									= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\wintersouls.w2ent", true );
		parent.resources.PushBack(parent.wintersouls);
		parent.sword_ring_effects 							= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\sword_ring_lukatiel\sword_ring_effects.w2ent", true );
		parent.resources.PushBack(parent.sword_ring_effects);
		parent.sword_ring_yrden_cone_dummy 					= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\sword_ring_lukatiel\sword_ring_yrden_cone_dummy.w2ent", true );
		parent.resources.PushBack(parent.sword_ring_yrden_cone_dummy);
		parent.great_swamp 									= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\great_swamp.w2ent", true );
		parent.resources.PushBack(parent.great_swamp);
		parent.fire_gnosis 									= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\fire_gnosis.w2ent", true );
		parent.resources.PushBack(parent.fire_gnosis);
		parent.sword_ring_aard_cone_dummy 					= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\sword_ring_lukatiel\sword_ring_aard_cone_dummy.w2ent", true );
		parent.resources.PushBack(parent.sword_ring_aard_cone_dummy);
		parent.sword_standard_effects 						= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\sword_ring_lukatiel\sword_standard_effects.w2ent", true );
		parent.resources.PushBack(parent.sword_standard_effects);




		parent.sword_ring_small_effects 					= (CEntityTemplate)LoadResourceAsync( 'sword_ring_small_effects' );
		parent.resources.PushBack(parent.sword_ring_small_effects);
		
		for( parent.i = 0; parent.i < parent.soundsArray.Size(); parent.i += 1 )
		{
			if ( !theSound.SoundIsBankLoaded( parent.soundsArray[parent.i] ) )
			{
				theSound.SoundLoadBank( parent.soundsArray[parent.i], true );
			}
		}
		
		parent.endState();
	}
}






statemachine class CommonSpellsSpawner
{
	var	fire_gnosis_effects 							,
		assassin					 			 		,
		assassin_dodge  			 					,
		wintersouls_effects 							,			
		runeword_4 			 			 			,
		blood_explode  			 					,
		great_swamp_effects							,
		mutation2_critical							,
		mutation_2_explode							,
		explosions										,
		swordless_hits								,
		mutation_1_hit_vampherd						,
		dummy_light_ent								,
		camera_cust									,
		portal_for_golems								,
		add_sword_trails								,
		quileg_effects								,
		permafrost_effects							,
		sword_ring_small_effects						,
		pc_igni_mines									,
		dracolizard_fire_projectile
		
		: CEntityTemplate; var resources : array<CEntityTemplate>; var soundsArray : array<string>; var timeCreation : float; var i : int; var fin : bool;

	function init()
	{
		Log("Spells: CommonSpellsSpawner init " );
		
		fin = false; GotoState('CommonSpellsSpawner_state');
	}
	
	function endState()
	{
		Log("Spells: " + this + ": Creation time = " + ( theGame.GetEngineTimeAsSeconds() - timeCreation ) ); /*spells_checkRes( resources, (string)this );*/ fin = true;
	}
}
state CommonSpellsSpawner_state in CommonSpellsSpawner
{

	
	event OnEnterState( prevStateName : name )
	{
		Log("Spells: CommonSpellsSpawner_state "  );
		parent.timeCreation = theGame.GetEngineTimeAsSeconds();	process();
	}
	entry function process()
	{
		parent.soundsArray.PushBack("fx_other.bnk");
	
		parent.dummy_light_ent 						= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\dummy_light_ent.w2ent", true );
		parent.resources.PushBack(parent.dummy_light_ent);
		
		parent.fire_gnosis_effects 				= (CEntityTemplate)LoadResourceAsync( 'fire_gnosis_effects' );
		parent.resources.PushBack(parent.fire_gnosis_effects);
		parent.assassin 							= (CEntityTemplate)LoadResourceAsync( 'assassin' );
		parent.resources.PushBack(parent.assassin);
		parent.assassin_dodge						= parent.assassin;
		parent.resources.PushBack(parent.assassin_dodge);
		parent.wintersouls_effects 				= (CEntityTemplate)LoadResourceAsync( 'wintersouls_effects' );
		parent.resources.PushBack(parent.wintersouls_effects);
		parent.runeword_4 						= (CEntityTemplate)LoadResourceAsync( 'runeword_4' );
		parent.resources.PushBack(parent.runeword_4);
		parent.blood_explode 						= (CEntityTemplate)LoadResourceAsync( 'blood_explode' );
		parent.resources.PushBack(parent.blood_explode);
		parent.great_swamp_effects 				= (CEntityTemplate)LoadResourceAsync( 'great_swamp_effects' );
		parent.resources.PushBack(parent.great_swamp_effects);
		parent.mutation2_critical 				= (CEntityTemplate)LoadResourceAsync( 'mutation2_critical' );
		parent.resources.PushBack(parent.mutation2_critical);
		parent.mutation_2_explode 				= (CEntityTemplate)LoadResourceAsync( 'mutation_2_explode' );
		parent.resources.PushBack(parent.mutation_2_explode);
		parent.explosions 						= (CEntityTemplate)LoadResourceAsync( 'explosions' );
		parent.resources.PushBack(parent.explosions);
		parent.swordless_hits 					= (CEntityTemplate)LoadResourceAsync( 'swordless_hits' );
		parent.resources.PushBack(parent.swordless_hits);
		parent.mutation_1_hit_vampherd 			= (CEntityTemplate)LoadResourceAsync( 'mutation_1_hit_vampherd' );
		parent.resources.PushBack(parent.mutation_1_hit_vampherd);
		parent.camera_cust 						= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\camera_cust.w2ent", true );
		parent.resources.PushBack(parent.camera_cust);
		parent.portal_for_golems 				= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\portal_for_golems.w2ent", true );
		parent.resources.PushBack(parent.portal_for_golems);
		parent.add_sword_trails 					= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\effects\add_sword_trails.w2ent", true );
		parent.resources.PushBack(parent.add_sword_trails);
		parent.quileg_effects 					= (CEntityTemplate)LoadResourceAsync( 'quileg_effects' );
		parent.resources.PushBack(parent.quileg_effects);
		parent.permafrost_effects 				= (CEntityTemplate)LoadResourceAsync( 'permafrost_effects' );
		parent.resources.PushBack(parent.permafrost_effects);
		parent.sword_ring_small_effects 		= (CEntityTemplate)LoadResourceAsync( 'sword_ring_small_effects' );
		parent.resources.PushBack(parent.sword_ring_small_effects);
		parent.dracolizard_fire_projectile 		= (CEntityTemplate)LoadResourceAsync("dlc\bob\data\gameplay\abilities\dracolizard\dracolizard_fire_projectile.w2ent", true );
		parent.resources.PushBack(parent.dracolizard_fire_projectile);
		parent.pc_igni_mines 						= (CEntityTemplate)LoadResourceAsync("dlc\magicspellsrev\data\entities\manual_aiming\mines\pc_igni_mines.w2ent", true );
		parent.resources.PushBack(parent.pc_igni_mines);
		
		for( parent.i = 0; parent.i < parent.soundsArray.Size(); parent.i += 1 )
		{
			if ( !theSound.SoundIsBankLoaded( parent.soundsArray[parent.i] ) )
			{
				theSound.SoundLoadBank( parent.soundsArray[parent.i], true );
			}
		}
		
		parent.endState();
	}
}




statemachine class AddCombatSpawner
{
	var	shield_add_spells 						,
		shield_add_spells_ice					 	,
		theta_weapon  			 					,
		theta_spear_throw 						,			
		addcombat_effects 			 			,
		addcombat_spear_lightning  			 	,
		addcombat_spear_line_spears				,
		addcombat_spear_mine						,
		addcombat_spear_line						,
		dummy_hand									,
		w_sithisblade_geralt						,
		addcombat_spear_lightning_strike		,
		addcombat_spear_lightning_ground_fx		
		
		: CEntityTemplate; var resources : array<CEntityTemplate>; var soundsArray : array<string>; var timeCreation : float; var i : int; var fin : bool;

	function init()
	{
		Log("Spells: AddCombatSpawner init " );
		
		fin = false; GotoState('AddCombatSpawner_state');
	}
	
	function endState()
	{
		Log("Spells: " + this + ": Creation time = " + ( theGame.GetEngineTimeAsSeconds() - timeCreation ) ); /*spells_checkRes( resources, (string)this );*/ fin = true;
	}
}
state AddCombatSpawner_state in AddCombatSpawner
{

	
	event OnEnterState( prevStateName : name )
	{
		Log("Spells: AddCombatSpawner_state "  );
		parent.timeCreation = theGame.GetEngineTimeAsSeconds();	process();
	}
	entry function process()
	{
		parent.soundsArray.PushBack("monster_dracolizard.bnk");
		parent.soundsArray.PushBack("magic_yennefer.bnk");
		parent.soundsArray.PushBack("qu_nml_103.bnk");
		parent.soundsArray.PushBack("monster_golem_dao.bnk");
		parent.soundsArray.PushBack("magic_man_mage.bnk");
		parent.soundsArray.PushBack("fx_enviro.bnk");
		parent.soundsArray.PushBack("monster_golem_ifryt.bnk");
		parent.soundsArray.PushBack("monster_nazair_guard.bnk");
		parent.soundsArray.PushBack("magic_imlerith.bnk");
		
		parent.shield_add_spells 					= (CEntityTemplate)LoadResourceAsync( "dlc\magicspellsrev\data\additional_combat\shield_add_spells.w2ent", true );
		parent.resources.PushBack(parent.shield_add_spells);
		parent.shield_add_spells_ice 				= (CEntityTemplate)LoadResourceAsync( "dlc\magicspellsrev\data\additional_combat\shield_add_spells_ice.w2ent", true );
		parent.resources.PushBack(parent.shield_add_spells_ice);
		parent.theta_weapon 							= (CEntityTemplate)LoadResourceAsync( "dlc\magicspellsrev\data\additional_combat\theta_weapon.w2ent", true );
		parent.resources.PushBack(parent.theta_weapon);
		parent.theta_spear_throw 					= (CEntityTemplate)LoadResourceAsync( "dlc\magicspellsrev\data\additional_combat\theta_spear_throw.w2ent", true );
		parent.resources.PushBack(parent.theta_spear_throw);
		parent.addcombat_effects 					= (CEntityTemplate)LoadResourceAsync( "dlc\magicspellsrev\data\additional_combat\addcombat_effects.w2ent", true );
		parent.resources.PushBack(parent.addcombat_effects);
		parent.addcombat_spear_lightning 			= (CEntityTemplate)LoadResourceAsync( "dlc\magicspellsrev\data\additional_combat\addcombat_spear_lightning.w2ent", true );
		parent.resources.PushBack(parent.addcombat_spear_lightning);
		parent.addcombat_spear_line 					= (CEntityTemplate)LoadResourceAsync( "dlc\magicspellsrev\data\additional_combat\addcombat_spear_line.w2ent", true );
		parent.resources.PushBack(parent.addcombat_spear_line);
		parent.addcombat_spear_line_spears 			= (CEntityTemplate)LoadResourceAsync( "dlc\magicspellsrev\data\additional_combat\addcombat_spear_line_spears.w2ent", true );
		parent.resources.PushBack(parent.addcombat_spear_line_spears);
		parent.addcombat_spear_mine 					= (CEntityTemplate)LoadResourceAsync( "dlc\magicspellsrev\data\additional_combat\addcombat_spear_mine.w2ent", true );
		parent.resources.PushBack(parent.addcombat_spear_mine);
		parent.dummy_hand 							= (CEntityTemplate)LoadResourceAsync( "dlc\magicspellsrev\data\additional_combat\blades\dummy_hand.w2ent", true );
		parent.resources.PushBack(parent.dummy_hand);
		parent.w_sithisblade_geralt 					= (CEntityTemplate)LoadResourceAsync( "dlc\magicspellsrev\data\additional_combat\blades\w_sithisblade_geralt.w2ent", true );
		parent.resources.PushBack(parent.w_sithisblade_geralt);
		parent.addcombat_spear_lightning_strike 	= (CEntityTemplate)LoadResourceAsync( "dlc\magicspellsrev\data\additional_combat\addcombat_spear_lightning_strike.w2ent", true );
		parent.resources.PushBack(parent.addcombat_spear_lightning_strike);
		parent.addcombat_spear_lightning_ground_fx = (CEntityTemplate)LoadResourceAsync( "dlc\magicspellsrev\data\additional_combat\addcombat_spear_lightning_ground_fx.w2ent", true );
		parent.resources.PushBack(parent.addcombat_spear_lightning_ground_fx);
		
		
		for( parent.i = 0; parent.i < parent.soundsArray.Size(); parent.i += 1 )
		{
			if ( !theSound.SoundIsBankLoaded( parent.soundsArray[parent.i] ) )
			{
				theSound.SoundLoadBank( parent.soundsArray[parent.i], true );
			}
		}
		
		parent.endState();
	}
}


statemachine class manAimSpawner
{
	var	hand_effects_aiming 						,
		hand_effects_shooting					 	,
		manaim_effects  			 				,
		marker										
		
		
		: CEntityTemplate; var resources : array<CEntityTemplate>; var soundsArray : array<string>; var timeCreation : float; var i : int; var fin : bool;

	function init()
	{
		Log("Spells: manAimSpawner init " );
		
		fin = false; GotoState('manAimSpawner_state');
	}
	
	function endState()
	{
		Log("Spells: " + this + ": Creation time = " + ( theGame.GetEngineTimeAsSeconds() - timeCreation ) ); /*spells_checkRes( resources, (string)this );*/ fin = true;
	}
}
state manAimSpawner_state in manAimSpawner
{

	
	event OnEnterState( prevStateName : name )
	{
		Log("Spells: manAimSpawner_state "  );
		parent.timeCreation = theGame.GetEngineTimeAsSeconds();	process();
	}
	entry function process()
	{
		parent.soundsArray.PushBack("monster_golem_dao.bnk");
		parent.soundsArray.PushBack("monster_dracolizard.bnk");
		parent.soundsArray.PushBack("ep2_mutations_09.bnk");
		parent.soundsArray.PushBack("monster_golem_ice.bnk");
		parent.soundsArray.PushBack("magic_sorceress.bnk");
		parent.soundsArray.PushBack("monster_scolopendromorph.bnk");
		parent.soundsArray.PushBack("magic_caranthil.bnk");
		parent.soundsArray.PushBack("ep2_mutations_06.bnk");
		parent.soundsArray.PushBack("magic_man_mage.bnk");
		parent.soundsArray.PushBack("magic_yennefer.bnk");
		parent.soundsArray.PushBack("monster_dettlaff_monster.bnk");
		parent.soundsArray.PushBack("monster_dettlaff_vampire.bnk");
		
		
		parent.hand_effects_aiming 					= (CEntityTemplate)LoadResourceAsync( "dlc\magicspellsrev\data\entities\manual_aiming\hand_effects_aiming.w2ent", true );
		parent.resources.PushBack(parent.hand_effects_aiming);
		parent.hand_effects_shooting 				= (CEntityTemplate)LoadResourceAsync( "dlc\magicspellsrev\data\entities\manual_aiming\hand_effects_shooting.w2ent", true );
		parent.resources.PushBack(parent.hand_effects_shooting);
		parent.manaim_effects 						= (CEntityTemplate)LoadResourceAsync('manaim_effects');
		parent.resources.PushBack(parent.manaim_effects);
		parent.marker 									= (CEntityTemplate)LoadResourceAsync( "dlc\magicspellsrev\data\entities\manual_aiming\mines\marker.w2ent", true );
		parent.resources.PushBack(parent.marker);
		
		
		
		
		
		for( parent.i = 0; parent.i < parent.soundsArray.Size(); parent.i += 1 )
		{
			if ( !theSound.SoundIsBankLoaded( parent.soundsArray[parent.i] ) )
			{
				theSound.SoundLoadBank( parent.soundsArray[parent.i], true );
			}
		}
		
		parent.endState();
	}
}


statemachine class SwordlessSpawner
{
	var	heavy_attack_aard_new 						,
		heavy_attack_igni_proj					 	,
		light_attack_igni  			 				,
		light_attack_axii_bolt						,
		light_attack_yrden                        	,
		heavy_attack_aard_slow                     	,
		heavy_attack_axii_frostproj                	,
		heavy_attack_quen_sphere                   	,
		magicalsword_yrden                         	,
		magicalsword_axii                          	,
		hands											,
		swordless_effects								,
		magicalsword
		
		: CEntityTemplate; var resources : array<CEntityTemplate>; var soundsArray : array<string>; var timeCreation : float; var i : int; var fin : bool;

	function init()
	{
		Log("Spells: SwordlessSpawner init " );
		
		fin = false; GotoState('SwordlessSpawner_state');
	}
	
	function endState()
	{
		Log("Spells: " + this + ": Creation time = " + ( theGame.GetEngineTimeAsSeconds() - timeCreation ) ); /*spells_checkRes( resources, (string)this );*/ fin = true;
	}
}
state SwordlessSpawner_state in SwordlessSpawner
{

	
	event OnEnterState( prevStateName : name )
	{
		Log("Spells: SwordlessSpawner_state "  );
		parent.timeCreation = theGame.GetEngineTimeAsSeconds();	process();
	}
	entry function process()
	{
		parent.soundsArray.PushBack("monster_golem_dao.bnk");
		parent.soundsArray.PushBack("monster_dracolizard.bnk");
		parent.soundsArray.PushBack("ep2_mutations_09.bnk");
		parent.soundsArray.PushBack("monster_golem_ice.bnk");
		parent.soundsArray.PushBack("magic_sorceress.bnk");
		parent.soundsArray.PushBack("monster_scolopendromorph.bnk");
		parent.soundsArray.PushBack("magic_caranthil.bnk");
		parent.soundsArray.PushBack("ep2_mutations_06.bnk");
		parent.soundsArray.PushBack("magic_man_mage.bnk");
		parent.soundsArray.PushBack("magic_yennefer.bnk");
		parent.soundsArray.PushBack("monster_dettlaff_monster.bnk");
		parent.soundsArray.PushBack("monster_dettlaff_vampire.bnk");
		
		
		parent.heavy_attack_aard_new 						= (CEntityTemplate)LoadResourceAsync( "dlc\magicspellsrev\data\entities\swordless\heavy_attack_aard_new.w2ent", true );
		parent.resources.PushBack(parent.heavy_attack_aard_new);
		parent.heavy_attack_igni_proj 						= (CEntityTemplate)LoadResourceAsync( "dlc\magicspellsrev\data\entities\swordless\heavy_attack_igni_proj.w2ent", true );
		parent.resources.PushBack(parent.heavy_attack_igni_proj);
		parent.light_attack_igni 							= (CEntityTemplate)LoadResourceAsync( "dlc\magicspellsrev\data\entities\swordless\light_attack_igni.w2ent", true );
		parent.resources.PushBack(parent.light_attack_igni);
		parent.light_attack_axii_bolt 						= (CEntityTemplate)LoadResourceAsync( "dlc\magicspellsrev\data\entities\swordless\light_attack_axii_bolt.w2ent", true );
		parent.resources.PushBack(parent.light_attack_axii_bolt);
		parent.light_attack_yrden 							= (CEntityTemplate)LoadResourceAsync( "dlc\magicspellsrev\data\entities\swordless\light_attack_yrden.w2ent", true );
		parent.resources.PushBack(parent.light_attack_yrden);
		parent.heavy_attack_aard_slow 						= (CEntityTemplate)LoadResourceAsync( "dlc\magicspellsrev\data\entities\swordless\heavy_attack_aard_slow.w2ent", true );
		parent.resources.PushBack(parent.heavy_attack_aard_slow);
		parent.heavy_attack_axii_frostproj 					= (CEntityTemplate)LoadResourceAsync( "dlc\magicspellsrev\data\entities\swordless\heavy_attack_axii_frostproj.w2ent", true );
		parent.resources.PushBack(parent.heavy_attack_axii_frostproj);
		parent.heavy_attack_quen_sphere 					= (CEntityTemplate)LoadResourceAsync( "dlc\magicspellsrev\data\entities\swordless\heavy_attack_quen_sphere.w2ent", true );
		parent.resources.PushBack(parent.heavy_attack_quen_sphere);
		parent.magicalsword_yrden 							= (CEntityTemplate)LoadResourceAsync( "dlc\magicspellsrev\data\entities\swordless\magicalsword_yrden.w2ent", true );
		parent.resources.PushBack(parent.magicalsword_yrden);
		parent.magicalsword_axii 							= (CEntityTemplate)LoadResourceAsync( "dlc\magicspellsrev\data\entities\swordless\magicalsword_axii.w2ent", true );
		parent.resources.PushBack(parent.magicalsword_axii);
		parent.hands 											= (CEntityTemplate)LoadResourceAsync( "dlc\magicspellsrev\data\entities\Swordless\hands.w2ent", true );
		parent.resources.PushBack(parent.hands);
		parent.swordless_effects 							= (CEntityTemplate)LoadResourceAsync( 'swordless_effects' );
		parent.resources.PushBack(parent.swordless_effects);
		parent.magicalsword 								= (CEntityTemplate)LoadResourceAsync( "dlc\magicspellsrev\data\entities\swordless\magicalsword.w2ent", true );
		parent.resources.PushBack(parent.magicalsword);

		
		for( parent.i = 0; parent.i < parent.soundsArray.Size(); parent.i += 1 )
		{
			if ( !theSound.SoundIsBankLoaded( parent.soundsArray[parent.i] ) )
			{
				theSound.SoundLoadBank( parent.soundsArray[parent.i], true );
			}
		}
		
		parent.endState();
	}
}
