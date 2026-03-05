function Spells_get_spell_info_trophy (item_name:name, out spell_name:name, out signskill:ESkill, out alternate:bool, out act_signtype:ESignType, out alt:int, out state_n:name, optional sign_hack : string, optional stam_hack : bool  ) : bool
{
	var allow 																	: bool;
	var signtype 																: ESignType;
	var item_name_tmp															: name;
	var sign_tmp																: string;

	allow = false;

	signtype = SignStringToEnum( sign_hack );
	if ( signtype == ST_None )
	{
		signtype = GetWitcherPlayer().GetEquippedSign();
	}

	if ( GetCustomBookSpellHold( signtype, item_name_tmp, sign_tmp ) ) 
	{ 	
		item_name = item_name_tmp;
		signtype = SignStringToEnum( sign_tmp ); 
	}

	allow = Spells_get_spell_info_general (signtype, item_name, spell_name, signskill, alternate, act_signtype, alt, state_n, sign_hack, stam_hack );
	
	if ( allow )
	{
		if ( FactsQuerySum( "geralt_was_fucking_sneaking" ) > 0 )
		{
			allow = spells_additionalStealthCheck( spell_name, state_n, alternate );
			if ( !allow )
			{
				thePlayer.DisplayActionDisallowedHudMessage( EIAB_Jump, false, false, true );
				thePlayer.SoundEvent("gui_no_stamina");
				
				alternate = false;
			}
		}
	}
	
	return allow;
}

function Spells_get_spell_info (item_name:name, out spell_name:name, out signskill:ESkill, out alternate:bool, out act_signtype:ESignType, out alt:int, out state_n:name, optional sign_hack : string, optional stam_hack : bool ) : bool
{
	var allow 																	: bool;
	var signtype 																: ESignType;
	var item_name_tmp															: name;
	var sign_tmp																: string;
	
	allow = false;
	
	signtype = SignStringToEnum( sign_hack );
	if ( signtype == ST_None )
	{
		signtype = GetWitcherPlayer().GetEquippedSign();
	}

	if ( GetCustomBookSpell( signtype, item_name_tmp, sign_tmp ) ) 
	{ 	
		item_name = item_name_tmp;
		signtype = SignStringToEnum( sign_tmp ); 
	}

	allow = Spells_get_spell_info_general (signtype, item_name, spell_name, signskill, alternate, act_signtype, alt, state_n, sign_hack, stam_hack );
	
	if ( allow )
	{
		if ( FactsQuerySum( "geralt_was_fucking_sneaking" ) > 0 )
		{
			allow = spells_additionalStealthCheck( spell_name, state_n, alternate );
			if ( !allow )
			{
				thePlayer.DisplayActionDisallowedHudMessage( EIAB_Jump, false, false, true );
				thePlayer.SoundEvent("gui_no_stamina");
				
				alternate = false;
			}
		}
	}
	
	return allow;
}


function Spells_get_spell_info_general ( signtype : ESignType, item_name:name, out spell_name:name, out signskill:ESkill, out alternate:bool, out act_signtype:ESignType, out alt:int, out state_n:name, optional sign_hack : string, optional stam_hack : bool ) : bool
{
	var allow 		: bool;

	allow = false;
	state_n = '';

	switch( item_name )
	{
		case 'black_tome':
		{
			allow = Spells_get_spell_info_general_by_item_BlackFire (signtype, item_name, spell_name, signskill, alternate, act_signtype, alt, state_n, sign_hack, stam_hack );
		}
		break;
		
		case 'fireyrden_tome':
		{
			allow = Spells_get_spell_info_general_by_item_FireGnosis (signtype, item_name, spell_name, signskill, alternate, act_signtype, alt, state_n, sign_hack, stam_hack );
		}
		break;
		
		case 'permafrost_tome':
		{
			allow = Spells_get_spell_info_general_by_item_Permafrost (signtype, item_name, spell_name, signskill, alternate, act_signtype, alt, state_n, sign_hack, stam_hack );
		}
		break;
		
		case 'necro_tome':
		{
			allow = Spells_get_spell_info_general_by_item_StoneEntity (signtype, item_name, spell_name, signskill, alternate, act_signtype, alt, state_n, sign_hack, stam_hack );
		}
		break;
		
		case 'igolem_tome':
		{
			allow = Spells_get_spell_info_general_by_item_IceEntity (signtype, item_name, spell_name, signskill, alternate, act_signtype, alt, state_n, sign_hack, stam_hack );
		}
		break;
		
		case 'fgolem_tome':
		{
			allow = Spells_get_spell_info_general_by_item_FireEntity (signtype, item_name, spell_name, signskill, alternate, act_signtype, alt, state_n, sign_hack, stam_hack );
		}
		break;
		
		case 'poisonyrden_tome':
		{
			allow = Spells_get_spell_info_general_by_item_GreatSwamp (signtype, item_name, spell_name, signskill, alternate, act_signtype, alt, state_n, sign_hack, stam_hack );
		}
		break;
		
		case 'elaxii_tome':
		{
			allow = Spells_get_spell_info_general_by_item_Energy (signtype, item_name, spell_name, signskill, alternate, act_signtype, alt, state_n, sign_hack, stam_hack );
		}
		break;
		
		case 'witch_tome':
		{
			allow = Spells_get_spell_info_general_by_item_ForestWitch (signtype, item_name, spell_name, signskill, alternate, act_signtype, alt, state_n, sign_hack, stam_hack );
		}
		break;
		
		case 'slow_tome':
		{
			allow = Spells_get_spell_info_general_by_item_Beauty (signtype, item_name, spell_name, signskill, alternate, act_signtype, alt, state_n, sign_hack, stam_hack );
		}
		break;
		
		case 'ghost_tome':
		{
			allow = Spells_get_spell_info_general_by_item_GraveWarden (signtype, item_name, spell_name, signskill, alternate, act_signtype, alt, state_n, sign_hack, stam_hack );
		}
		break;
		
		case 'teleport_tome':
		{
			allow = Spells_get_spell_info_general_by_item_Transference (signtype, item_name, spell_name, signskill, alternate, act_signtype, alt, state_n, sign_hack, stam_hack );
		}
		break;
		
		case 'weight_tome':
		{
			allow = Spells_get_spell_info_general_by_item_Carrying (signtype, item_name, spell_name, signskill, alternate, act_signtype, alt, state_n, sign_hack, stam_hack );
		}
		break;
			
		case 'neverwinter_tome':
		{
			allow = Spells_get_spell_info_general_by_item_WinterSouls (signtype, item_name, spell_name, signskill, alternate, act_signtype, alt, state_n, sign_hack, stam_hack );
		}
		break;
		
		case 'meteorfire_tome':
		{
			allow = Spells_get_spell_info_general_by_item_MeteorFire (signtype, item_name, spell_name, signskill, alternate, act_signtype, alt, state_n, sign_hack, stam_hack );
		}
		break;
		
		case 'meteorice_tome':
		{
			allow = Spells_get_spell_info_general_by_item_MeteorFrost (signtype, item_name, spell_name, signskill, alternate, act_signtype, alt, state_n, sign_hack, stam_hack );
		}
		break;
		
		case 'iceblast_tome':
		{
			allow = Spells_get_spell_info_general_by_item_WhiteSphere (signtype, item_name, spell_name, signskill, alternate, act_signtype, alt, state_n, sign_hack, stam_hack );
		}
		break;
		
		case 'fire2_tome':
		{
			allow = Spells_get_spell_info_general_by_item_Quileg (signtype, item_name, spell_name, signskill, alternate, act_signtype, alt, state_n, sign_hack, stam_hack );
		}
		break;
		
		case 'gwin_tome':
		{
			allow = Spells_get_spell_info_general_by_item_OldGods (signtype, item_name, spell_name, signskill, alternate, act_signtype, alt, state_n, sign_hack, stam_hack );
		}
		break;
		
		case 'sword_tome':
		{
			allow = Spells_get_spell_info_general_by_item_Lukatiel (signtype, item_name, spell_name, signskill, alternate, act_signtype, alt, state_n, sign_hack, stam_hack );
		}
		break;
		
		case 'vampire_tome':
		{
			allow = Spells_get_spell_info_general_by_item_BloodMoon (signtype, item_name, spell_name, signskill, alternate, act_signtype, alt, state_n, sign_hack, stam_hack );
		}
		break;
		
		case 'assassin_tome':
		{
			allow = Spells_get_spell_info_general_by_item_Assassin (signtype, item_name, spell_name, signskill, alternate, act_signtype, alt, state_n, sign_hack, stam_hack );
		}
		break;
		
		case 'aardslow_tome':
		{
			allow = Spells_get_spell_info_general_by_item_EyeOfTheStorm (signtype, item_name, spell_name, signskill, alternate, act_signtype, alt, state_n, sign_hack, stam_hack );
		}
		break;
		
		case 'invisible_tome':
		{
			allow = Spells_get_spell_info_general_by_item_ClearHorizon (signtype, item_name, spell_name, signskill, alternate, act_signtype, alt, state_n, sign_hack, stam_hack );
		}
		break;
		default: allow = false;		
		break;
	}
	
	return allow && state_n != '';
}


function Spells_get_spell_info_general_by_item_BlackFire( signtype : ESignType, item_name:name, out spell_name:name, out signskill:ESkill, out alternate:bool, out act_signtype:ESignType, out alt:int, out state_n:name, optional sign_hack : string, optional stam_hack : bool ) : bool
{
	var allow	: bool;

	state_n = 'BlackFireSpells';

	if ( signtype == ST_Yrden )
	{	
		alt = 0;
		signskill = S_Magic_3;
		act_signtype = ST_Yrden;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'black_fire_trap';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Quen )
	{	
		alt = 0;
		signskill = S_Magic_4;
		act_signtype = ST_Quen;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'black_fire_shield';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Igni )
	{	
		alt = 1;
		alternate = true;
		act_signtype = ST_Igni;
		signskill = S_Magic_s02;
		spell_name = 'black_fire_stream';
		allow = true;
	}
	else 
	if ( signtype == ST_Axii )
	{	
		alt = 0;
		signskill = S_Magic_5;
		act_signtype = ST_Axii;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			thePlayer.SetBehaviorVariable( 'axiiResisted', 0.f );
			thePlayer.SetBehaviorVariable( 'bStopSign', 0.f );
			thePlayer.SetBehaviorVariable( 'bSignUpgrade', 1.f );
			spell_name = 'black_fire_projectile';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Aard )
	{	
		alt = 0;
		signskill = S_Magic_1;
		act_signtype = ST_Igni;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'black_fire_cone';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	
	return allow && state_n != '';
}

function Spells_get_spell_info_general_by_item_FireGnosis( signtype : ESignType, item_name:name, out spell_name:name, out signskill:ESkill, out alternate:bool, out act_signtype:ESignType, out alt:int, out state_n:name, optional sign_hack : string, optional stam_hack : bool ) : bool
{
	var allow	: bool;
	
	state_n = 'FireGnosisSpells';

	if ( signtype == ST_Yrden )
	{	
		alt = 0;
		signskill = S_Magic_3;
		act_signtype = ST_Yrden;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'fire_gnosis_trap';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Quen )
	{	
		alt = 0;
		signskill = S_Magic_4;
		act_signtype = ST_Quen;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			//thePlayer.SetBehaviorVariable( 'axiiResisted', 0.f );
			//thePlayer.SetBehaviorVariable( 'bStopSign', 0.f );
			//thePlayer.SetBehaviorVariable( 'bSignUpgrade', 1.f );
			spell_name = 'fireflies';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Igni )
	{	
		alt = 1;
		alternate = true;
		act_signtype = ST_Igni;
		signskill = S_Magic_s02;
		spell_name = 'fire_gnosis_stream';
		allow = true;
	}
	else 
	if ( signtype == ST_Axii )
	{	
		alt = 0;
		signskill = S_Magic_5;
		act_signtype = ST_Axii;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			thePlayer.SetBehaviorVariable( 'axiiResisted', 0.f );
			thePlayer.SetBehaviorVariable( 'bStopSign', 0.f );
			thePlayer.SetBehaviorVariable( 'bSignUpgrade', 1.f );
			spell_name = 'fire_gnosis_fireball';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Aard )
	{	
		alt = 0;
		signskill = S_Magic_1;
		act_signtype = ST_Igni;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'fire_gnosis_cone';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	
	return allow && state_n != '';
}

function Spells_get_spell_info_general_by_item_Permafrost( signtype : ESignType, item_name:name, out spell_name:name, out signskill:ESkill, out alternate:bool, out act_signtype:ESignType, out alt:int, out state_n:name, optional sign_hack : string, optional stam_hack : bool ) : bool
{
	var allow	: bool;
	
	state_n = 'PermafrostSpells';

	if ( signtype == ST_Yrden )
	{	
		alt = 0;
		signskill = S_Magic_3;
		act_signtype = ST_Yrden;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'permafrost_trap';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Quen )
	{	
		alt = 0;
		signskill = S_Magic_4;
		act_signtype = ST_Quen;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'hybernation';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Igni )
	{	
		alt = 1;
		alternate = true;
		act_signtype = ST_Igni;
		signskill = S_Magic_s02;
		spell_name = 'permafrost_stream';
		allow = true;
	}
	else 
	if ( signtype == ST_Axii )
	{	
		alt = 0;
		signskill = S_Magic_5;
		act_signtype = ST_Axii;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			thePlayer.SetBehaviorVariable( 'axiiResisted', 0.f );
			thePlayer.SetBehaviorVariable( 'bStopSign', 0.f );
			thePlayer.SetBehaviorVariable( 'bSignUpgrade', 1.f );
			spell_name = 'permafrost_spear';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Aard )
	{	
		alt = 0;
		signskill = S_Magic_1;
		act_signtype = ST_Igni;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'permafrost_cone';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	
	return allow && state_n != '';
}

function Spells_get_spell_info_general_by_item_StoneEntity( signtype : ESignType, item_name:name, out spell_name:name, out signskill:ESkill, out alternate:bool, out act_signtype:ESignType, out alt:int, out state_n:name, optional sign_hack : string, optional stam_hack : bool ) : bool
{
	var allow	: bool;
	
	state_n = 'RockWatcherSpells';

	if ( signtype == ST_Yrden )
	{	
		alt = 1;
		signskill = S_Magic_3;
		act_signtype = ST_Yrden;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'stone_golem';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Igni )
	{	
		alt = 0;
		signskill = S_Magic_2;
		act_signtype = ST_Igni;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'stone_line';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Axii )
	{	
		alt = 0;
		signskill = S_Magic_5;
		act_signtype = ST_Axii;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			//thePlayer.SetBehaviorVariable( 'axiiResisted', 0.f );
			//thePlayer.SetBehaviorVariable( 'bStopSign', 0.f );
			//thePlayer.SetBehaviorVariable( 'bSignUpgrade', 1.f );
			spell_name = 'stone_projectile';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Aard )
	{	
		alt = 1;
		signskill = S_Magic_1;
		act_signtype = ST_Aard;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'stone_area';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	
	return allow && state_n != '';
}

function Spells_get_spell_info_general_by_item_IceEntity( signtype : ESignType, item_name:name, out spell_name:name, out signskill:ESkill, out alternate:bool, out act_signtype:ESignType, out alt:int, out state_n:name, optional sign_hack : string, optional stam_hack : bool ) : bool
{
	var allow	: bool;
	
	state_n = 'IceEntitySpells';

	if ( signtype == ST_Yrden )
	{	
		alt = 1;
		signskill = S_Magic_3;
		act_signtype = ST_Yrden;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'ice_golem';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Igni )
	{	
		alt = 0;
		signskill = S_Magic_2;
		act_signtype = ST_Igni;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'ice_line';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Axii )
	{	
		alt = 0;
		signskill = S_Magic_5;
		act_signtype = ST_Axii;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			//thePlayer.SetBehaviorVariable( 'axiiResisted', 0.f );
			//thePlayer.SetBehaviorVariable( 'bStopSign', 0.f );
			//thePlayer.SetBehaviorVariable( 'bSignUpgrade', 1.f );
			spell_name = 'iceentity_projectile';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Aard )
	{	
		alt = 1;
		signskill = S_Magic_1;
		act_signtype = ST_Aard;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'ice_area'; 
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	
	return allow && state_n != '';
}

function Spells_get_spell_info_general_by_item_FireEntity( signtype : ESignType, item_name:name, out spell_name:name, out signskill:ESkill, out alternate:bool, out act_signtype:ESignType, out alt:int, out state_n:name, optional sign_hack : string, optional stam_hack : bool ) : bool
{
	var allow	: bool;
	
	state_n = 'FireEntitySpells';

	if ( signtype == ST_Yrden )
	{	
		alt = 1;
		signskill = S_Magic_3;
		act_signtype = ST_Yrden;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'fire_golem';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Igni )
	{	
		alt = 0;
		signskill = S_Magic_2;
		act_signtype = ST_Igni;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'fire_line';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Axii )
	{	
		alt = 0;
		signskill = S_Magic_5;
		act_signtype = ST_Axii;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			thePlayer.SetBehaviorVariable( 'axiiResisted', 0.f );
			thePlayer.SetBehaviorVariable( 'bStopSign', 0.f );
			thePlayer.SetBehaviorVariable( 'bSignUpgrade', 1.f );
			spell_name = 'fireentity_projectile';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Aard )
	{	
		alt = 1;
		signskill = S_Magic_1;
		act_signtype = ST_Aard;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'fire_area';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	
	return allow && state_n != '';
}

function Spells_get_spell_info_general_by_item_GreatSwamp( signtype : ESignType, item_name:name, out spell_name:name, out signskill:ESkill, out alternate:bool, out act_signtype:ESignType, out alt:int, out state_n:name, optional sign_hack : string, optional stam_hack : bool ) : bool
{
	var allow	: bool;
	
	state_n = 'GreatSwampSpells';

	if ( signtype == ST_Yrden )
	{	
		alt = 0;
		signskill = S_Magic_3;
		act_signtype = ST_Yrden;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'great_swamp_trap';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else
	if ( signtype == ST_Quen )
	{	
		alt = 0;
		signskill = S_Magic_4;
		act_signtype = ST_Quen;
		
		if ( ( spells_has_enough_stamina ( signskill ) && ( is_holding_sword_spells() || GetMagicVigil().filling_custom_spell_book ) ) || stam_hack )
		{
			spell_name = 'poison_blade';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Igni )
	{	
		alt = 1;
		alternate = true;
		act_signtype = ST_Igni;
		signskill = S_Magic_s02;
		spell_name = 'great_swamp_stream';
		allow = true;
	}
	else 
	if ( signtype == ST_Axii )
	{	
		alt = 0;
		signskill = S_Magic_5;
		act_signtype = ST_Axii;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			thePlayer.SetBehaviorVariable( 'axiiResisted', 0.f );
			thePlayer.SetBehaviorVariable( 'bStopSign', 0.f );
			thePlayer.SetBehaviorVariable( 'bSignUpgrade', 1.f );
			spell_name = 'great_swamp_venom';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Aard )
	{	
		alt = 0;
		signskill = S_Magic_1;
		act_signtype = ST_Igni;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'great_swamp_cone';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	
	return allow && state_n != '';
}

function Spells_get_spell_info_general_by_item_Energy( signtype : ESignType, item_name:name, out spell_name:name, out signskill:ESkill, out alternate:bool, out act_signtype:ESignType, out alt:int, out state_n:name, optional sign_hack : string, optional stam_hack : bool ) : bool
{
	var allow	: bool;
	
	state_n = 'EnergySpells';

	if ( signtype == ST_Yrden )
	{	
		alt = 0;
		signskill = S_Magic_3;
		act_signtype = ST_Yrden;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'energy_circle';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Quen )
	{	
		alt = 0;
		signskill = S_Magic_4;
		act_signtype = ST_Quen;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'energy_shield';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Igni )
	{	
		alt = 1;
		alternate = true;
		act_signtype = ST_Igni;
		signskill = S_Magic_s02;
		spell_name = 'energy_stream';
		allow = true;
	}
	else 
	if ( signtype == ST_Axii )
	{	
		alt = 0;
		signskill = S_Magic_5;
		act_signtype = ST_Axii;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			thePlayer.SetBehaviorVariable( 'axiiResisted', 0.f );
			thePlayer.SetBehaviorVariable( 'bStopSign', 0.f );
			thePlayer.SetBehaviorVariable( 'bSignUpgrade', 1.f );
			spell_name = 'energy_lightning';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Aard )
	{	
		alt = 0;
		signskill = S_Magic_1;
		act_signtype = ST_Aard;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'energy_cone';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	
	return allow && state_n != '';
}

function Spells_get_spell_info_general_by_item_ForestWitch( signtype : ESignType, item_name:name, out spell_name:name, out signskill:ESkill, out alternate:bool, out act_signtype:ESignType, out alt:int, out state_n:name, optional sign_hack : string, optional stam_hack : bool ) : bool
{
	var allow	: bool;
	
	state_n = 'ForestWitchSpells';

	if ( signtype == ST_Yrden )
	{	
		alt = 1;
		signskill = S_Magic_3;
		act_signtype = ST_Yrden;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'black_panther';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Axii )
	{	
		alt = 0;
		signskill = S_Magic_3;
		act_signtype = ST_Yrden;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'witch_root';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Aard )
	{	
		alt = 0;
		signskill = S_Magic_1;
		act_signtype = ST_Aard;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'rootstrain';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	
	return allow && state_n != '';
}

function Spells_get_spell_info_general_by_item_Beauty( signtype : ESignType, item_name:name, out spell_name:name, out signskill:ESkill, out alternate:bool, out act_signtype:ESignType, out alt:int, out state_n:name, optional sign_hack : string, optional stam_hack : bool ) : bool
{
	var allow	: bool;
	
	state_n = 'ScrollofBeauty';

	if ( signtype == ST_Yrden )
	{	
		alt = 0;
		signskill = S_Magic_3;
		act_signtype = ST_Yrden;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'arena_of_dancers';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else
	if ( signtype == ST_Igni )
	{	
		alt = 0;
		signskill = S_Magic_2;
		act_signtype = ST_Igni;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'moon_dagger';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else
	if ( signtype == ST_Axii )
	{	
		alt = 0;
		signskill = S_Magic_5;
		act_signtype = ST_Igni;
		
		//if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		//{
			spell_name = 'ardat_bow';
			allow = true;
		//}
		//else
		//{
		//	thePlayer.SoundEvent("gui_no_stamina");
		//	allow = false;
		//}
	}
	else 
	if ( signtype == ST_Aard )
	{	
		alt = 0;
		signskill = S_Magic_1;
		act_signtype = ST_Igni;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'sand_pillars';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else
	{
		alt = 0;
		signskill = S_Magic_2;
		act_signtype = ST_Igni;
		
		if ( spells_has_enough_stamina_custom ( ( Spells_overall_stamina_cost() / 2 ) ) || stam_hack )
		{
			spell_name = 'death_from_behind';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	
	return allow && state_n != '';
}

function Spells_get_spell_info_general_by_item_GraveWarden( signtype : ESignType, item_name:name, out spell_name:name, out signskill:ESkill, out alternate:bool, out act_signtype:ESignType, out alt:int, out state_n:name, optional sign_hack : string, optional stam_hack : bool ) : bool
{
	var allow	: bool;
	
	state_n = 'GraveWardenSpells';

	if ( signtype == ST_Yrden )
	{	
		alt = 0;
		signskill = S_Magic_3;
		act_signtype = ST_Yrden;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'torn_veil';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Quen )
	{	
		alt = 0;
		signskill = S_Magic_4;
		act_signtype = ST_Quen;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'abyss_watcher';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Axii )
	{	
		alt = 0;
		signskill = S_Magic_5;
		act_signtype = ST_Axii;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			thePlayer.SetBehaviorVariable( 'axiiResisted', 0.f );
			thePlayer.SetBehaviorVariable( 'bStopSign', 0.f );
			thePlayer.SetBehaviorVariable( 'bSignUpgrade', 0.f );
			spell_name = 'exile';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Aard )
	{	
		alt = 0;
		signskill = S_Magic_1;
		act_signtype = ST_Igni;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'grave_flame';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	
	return allow && state_n != '';
}

function Spells_get_spell_info_general_by_item_Transference( signtype : ESignType, item_name:name, out spell_name:name, out signskill:ESkill, out alternate:bool, out act_signtype:ESignType, out alt:int, out state_n:name, optional sign_hack : string, optional stam_hack : bool ) : bool
{
	var allow	: bool;
	
	state_n = 'Transference';
	
	if ( signtype == ST_Yrden )
	{	
		alt = 0;
		signskill = S_Magic_3;
		act_signtype = ST_Axii;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			thePlayer.SetBehaviorVariable( 'axiiResisted', 0.f );
			thePlayer.SetBehaviorVariable( 'bStopSign', 0.f );
			thePlayer.SetBehaviorVariable( 'bSignUpgrade', 0.f );
			spell_name = 'teleportation_spell';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Aard )
	{	
		alt = 0;
		signskill = S_Magic_5;
		act_signtype = ST_Axii;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			thePlayer.SetBehaviorVariable( 'axiiResisted', 0.f );
			thePlayer.SetBehaviorVariable( 'bStopSign', 1.f );
			thePlayer.SetBehaviorVariable( 'bSignUpgrade', 1.f );
			spell_name = 'transference_spell';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Igni )
	{	
		alt = 0;
		signskill = S_Magic_2;
		act_signtype = ST_Igni;
		
		if ( ( spells_has_enough_stamina ( signskill ) && ( is_holding_sword_spells() || GetMagicVigil().filling_custom_spell_book ) ) || stam_hack )
		{
			spell_name = 'death_harbinger';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Axii )
	{	
		alt = 0;
		signskill = S_Magic_5;
		act_signtype = ST_Igni;
		
		//if ( ( spells_has_enough_stamina ( signskill ) && ( is_holding_sword_spells() || GetMagicVigil().filling_custom_spell_book ) ) || stam_hack )
		//{
			spell_name = 'theta_weapon';
			allow = true;
		//}
		//else
		//{
		//	thePlayer.SoundEvent("gui_no_stamina");
		//	allow = false;
		//}
	}
	else
	{
		alt = 0;
		signskill = S_Magic_4;
		act_signtype = ST_Quen;
		
		if ( spells_has_enough_stamina_custom ( 10 ) || stam_hack )
		{
			spell_name = 'space_distort_spell';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	
	return allow && state_n != '';
}

function Spells_get_spell_info_general_by_item_Carrying( signtype : ESignType, item_name:name, out spell_name:name, out signskill:ESkill, out alternate:bool, out act_signtype:ESignType, out alt:int, out state_n:name, optional sign_hack : string, optional stam_hack : bool ) : bool
{
	var allow	: bool;
	
	state_n = 'TomeOfCarrying';

	if ( signtype == ST_Yrden )
	{	
		alt = 0;
		signskill = S_Magic_3;
		act_signtype = ST_Axii;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			thePlayer.SetBehaviorVariable( 'axiiResisted', 0.f );
			thePlayer.SetBehaviorVariable( 'bStopSign', 0.f );
			thePlayer.SetBehaviorVariable( 'bSignUpgrade', 0.f );
			spell_name = 'void_book_spell';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Igni )
	{	
		alt = 0;
		signskill = S_Magic_2;
		act_signtype = ST_Axii;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'light_source_spell';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Aard )
	{	
		alt = 0;
		signskill = S_Magic_4;
		act_signtype = ST_Quen;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'spells_seeker';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else
	{
		alt = 0;
		signskill = S_Magic_4;
		act_signtype = ST_Quen;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'carry_spell';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	
	return allow && state_n != '';
}

function Spells_get_spell_info_general_by_item_WinterSouls( signtype : ESignType, item_name:name, out spell_name:name, out signskill:ESkill, out alternate:bool, out act_signtype:ESignType, out alt:int, out state_n:name, optional sign_hack : string, optional stam_hack : bool ) : bool
{
	var allow	: bool;
	
	state_n = 'WinterSoulsSpells';

	if ( signtype == ST_Yrden )
	{	
		alt = 0;
		signskill = S_Magic_3;
		act_signtype = ST_Axii;
		
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			thePlayer.SetBehaviorVariable( 'axiiResisted', 0.f );
			thePlayer.SetBehaviorVariable( 'bStopSign', 0.f );
			thePlayer.SetBehaviorVariable( 'bSignUpgrade', 0.f );
			spell_name = 'winter_souls_tornado';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
		
	}
	else 
	if ( signtype == ST_Quen )
	{	
		alt = 0;
		signskill = S_Magic_4;
		act_signtype = ST_Quen;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'winter_souls_shield';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
		
	}
	else 
	if ( signtype == ST_Igni )
	{	
		alt = 1;
		alternate = true;
		act_signtype = ST_Igni;
		signskill = S_Magic_s02;
		spell_name = 'winter_souls_stream';
		allow = true;
	}
	else 
	if ( signtype == ST_Axii )
	{	
		alt = 0;
		signskill = S_Magic_5;
		act_signtype = ST_Igni;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'winter_souls_cone';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Aard )
	{	
		alt = 1;
		signskill = S_Magic_1;
		act_signtype = ST_Aard;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'winter_souls_blast';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	
	return allow && state_n != '';
}

function Spells_get_spell_info_general_by_item_MeteorFire( signtype : ESignType, item_name:name, out spell_name:name, out signskill:ESkill, out alternate:bool, out act_signtype:ESignType, out alt:int, out state_n:name, optional sign_hack : string, optional stam_hack : bool ) : bool
{
	var allow	: bool;
	
	state_n = 'MeteorFire';

	if ( signtype == ST_Igni )
	{	
		alt = 0;
		signskill = S_Magic_5;
		act_signtype = ST_Igni;
		
		if ( ( spells_has_enough_stamina ( signskill ) && ( is_holding_sword_spells() || GetMagicVigil().filling_custom_spell_book ) ) || stam_hack )
		{
			spell_name = 'flame_of_dawn';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else
	{
		alt = 0;
		signskill = S_Magic_5;
		act_signtype = ST_Axii;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			thePlayer.SetBehaviorVariable( 'axiiResisted', 0.f );
			thePlayer.SetBehaviorVariable( 'bStopSign', 0.f );
			thePlayer.SetBehaviorVariable( 'bSignUpgrade', 0.f );
			spell_name = 'meteor_fire';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	
	return allow && state_n != '';
}

function Spells_get_spell_info_general_by_item_MeteorFrost( signtype : ESignType, item_name:name, out spell_name:name, out signskill:ESkill, out alternate:bool, out act_signtype:ESignType, out alt:int, out state_n:name, optional sign_hack : string, optional stam_hack : bool ) : bool
{
	var allow	: bool;
	
	state_n = 'W3MeteorFrostSpells';

	if ( signtype == ST_Igni )
	{	
		alt = 0;
		signskill = S_Magic_5;
		act_signtype = ST_Igni;
		
		if ( ( spells_has_enough_stamina ( signskill ) && ( is_holding_sword_spells() || GetMagicVigil().filling_custom_spell_book ) ) || stam_hack )
		{
			spell_name = 'blade_of_winter';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else
	{
		alt = 0;
		signskill = S_Magic_5;
		act_signtype = ST_Axii;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			thePlayer.SetBehaviorVariable( 'axiiResisted', 0.f );
			thePlayer.SetBehaviorVariable( 'bStopSign', 0.f );
			thePlayer.SetBehaviorVariable( 'bSignUpgrade', 0.f );
			spell_name = 'meteor_frost';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	
	return allow && state_n != '';
}

function Spells_get_spell_info_general_by_item_WhiteSphere( signtype : ESignType, item_name:name, out spell_name:name, out signskill:ESkill, out alternate:bool, out act_signtype:ESignType, out alt:int, out state_n:name, optional sign_hack : string, optional stam_hack : bool ) : bool
{
	var allow	: bool;
	
	state_n = 'IceBlast';

	alt = 0;
	signskill = S_Magic_5;
	act_signtype = ST_Axii;

	if ( signtype == ST_Igni )
	{	
		alt = 0;
		signskill = S_Magic_5;
		act_signtype = ST_Igni;
		
		if ( ( spells_has_enough_stamina ( signskill ) && ( is_holding_sword_spells() || GetMagicVigil().filling_custom_spell_book ) ) || stam_hack )
		{
			spell_name = 'ice_blade';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else
	{
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			thePlayer.SetBehaviorVariable( 'axiiResisted', 0.f );
			thePlayer.SetBehaviorVariable( 'bStopSign', 0.f );
			thePlayer.SetBehaviorVariable( 'bSignUpgrade', 0.f );
			spell_name = 'iceblast';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	
	return allow && state_n != '';
}

function Spells_get_spell_info_general_by_item_Quileg( signtype : ESignType, item_name:name, out spell_name:name, out signskill:ESkill, out alternate:bool, out act_signtype:ESignType, out alt:int, out state_n:name, optional sign_hack : string, optional stam_hack : bool ) : bool
{
	var allow	: bool;
	
	state_n = 'QulegPyromancy';

	if ( signtype == ST_Yrden )
	{	
		alt = 1;
		signskill = S_Magic_3;
		act_signtype = ST_Yrden;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'fire_vortex';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Quen )
	{	
		alt = 0;
		signskill = S_Magic_4;
		act_signtype = ST_Quen;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'quileg_shield';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Igni )
	{	
		alt = 1;
		alternate = true;
		act_signtype = ST_Igni;
		signskill = S_Magic_s02;
		spell_name = 'quileg_stream';
		allow = true;
	}
	else 
	if ( signtype == ST_Axii )
	{	
		alt = 0;
		signskill = S_Magic_5;
		act_signtype = ST_Axii;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			thePlayer.SetBehaviorVariable( 'axiiResisted', 0.f );
			thePlayer.SetBehaviorVariable( 'bStopSign', 0.f );
			thePlayer.SetBehaviorVariable( 'bSignUpgrade', 0.f );
			spell_name = 'quileg_meteors';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Aard )
	{	
		alt = 1;
		signskill = S_Magic_1;
		act_signtype = ST_Aard;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'quileg_blast';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	
	return allow && state_n != '';
}

function Spells_get_spell_info_general_by_item_BloodMoon( signtype : ESignType, item_name:name, out spell_name:name, out signskill:ESkill, out alternate:bool, out act_signtype:ESignType, out alt:int, out state_n:name, optional sign_hack : string, optional stam_hack : bool ) : bool
{
	var allow	: bool;
	
	state_n = 'BloodMoonSpells';

	if ( signtype == ST_Yrden )
	{	
		alt = 1;
		signskill = S_Magic_3;
		act_signtype = ST_Yrden;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'blood_moon_trap';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Quen )
	{	
		alt = 0;
		signskill = S_Magic_4;
		act_signtype = ST_Quen;
		
		if ( spells_has_enough_stamina_custom ( 10 ) || stam_hack )
		{
			spell_name = 'pure_existence';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Igni )
	{	
		alt = 0;
		signskill = S_Magic_5;
		act_signtype = ST_Igni;
		
		if ( ( spells_has_enough_stamina ( signskill ) && ( is_holding_sword_spells() || GetMagicVigil().filling_custom_spell_book ) ) || stam_hack )
		{
			spell_name = 'vampiric_flame';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Axii )
	{	
		alt = 0;
		signskill = S_Magic_5;
		act_signtype = ST_Axii;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			thePlayer.SetBehaviorVariable( 'axiiResisted', 0.f );
			thePlayer.SetBehaviorVariable( 'bStopSign', 0.f );
			thePlayer.SetBehaviorVariable( 'bSignUpgrade', 0.f );
			spell_name = 'valerie_devour';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Aard )
	{	
		alt = 0;
		signskill = S_Magic_1;
		act_signtype = ST_Aard;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'blood_cone';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
		
	}
	
	return allow && state_n != '';
}

function Spells_get_spell_info_general_by_item_Assassin( signtype : ESignType, item_name:name, out spell_name:name, out signskill:ESkill, out alternate:bool, out act_signtype:ESignType, out alt:int, out state_n:name, optional sign_hack : string, optional stam_hack : bool ) : bool
{
	var allow	: bool;
	
	state_n = 'AssassinSpells';

	if ( signtype == ST_Yrden )
	{	
		alt = 0;
		signskill = S_Magic_3;
		act_signtype = ST_Axii;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			thePlayer.SetBehaviorVariable( 'axiiResisted', 0.f );
			thePlayer.SetBehaviorVariable( 'bStopSign', 0.f );
			thePlayer.SetBehaviorVariable( 'bSignUpgrade', 0.f );
			spell_name = 'assassin_tornado';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Quen )
	{	
		alt = 0;
		signskill = S_Magic_4;
		act_signtype = ST_Quen;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'assassin_bless';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Igni )
	{	
		alt = 0;
		signskill = S_Magic_5;
		act_signtype = ST_Axii;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			thePlayer.SetBehaviorVariable( 'axiiResisted', 0.f );
			thePlayer.SetBehaviorVariable( 'bStopSign', 1.f );
			thePlayer.SetBehaviorVariable( 'bSignUpgrade', 1.f );
			spell_name = 'assassin_execution';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Axii )
	{	
		alt = 0;
		signskill = S_Magic_5;
		act_signtype = ST_Axii;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			thePlayer.SetBehaviorVariable( 'axiiResisted', 0.f );
			thePlayer.SetBehaviorVariable( 'bStopSign', 0.f );
			thePlayer.SetBehaviorVariable( 'bSignUpgrade', 0.f );
			spell_name = 'assassin_curse';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Aard )
	{	
		alt = 0;
		signskill = S_Magic_1;
		act_signtype = ST_Igni;
		
		if ( ( spells_has_enough_stamina ( signskill ) && ( is_holding_sword_spells(true) || GetMagicVigil().filling_custom_spell_book ) ) || stam_hack )
		{
			spell_name = 'assassin_chain';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	
	return allow && state_n != '';
}

function Spells_get_spell_info_general_by_item_EyeOfTheStorm( signtype : ESignType, item_name:name, out spell_name:name, out signskill:ESkill, out alternate:bool, out act_signtype:ESignType, out alt:int, out state_n:name, optional sign_hack : string, optional stam_hack : bool ) : bool
{
	var allow	: bool;
	
	state_n = 'EyeOfTheStorm';

	if ( signtype == ST_Aard )
	{	
		alt = 1;
		signskill = S_Magic_1;
		act_signtype = ST_Aard;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'dead_time';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Axii )
	{	
		alt = 0;
		signskill = S_Magic_2;
		act_signtype = ST_Axii;
		
		if ( ( spells_has_enough_stamina ( signskill ) && ( is_holding_sword_spells() || GetMagicVigil().filling_custom_spell_book ) ) || stam_hack )
		{
			spell_name = 'zeitgeist';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Igni )
	{	
		alt = 0;
		signskill = S_Magic_5;
		act_signtype = ST_Igni;
		
		//if ( ( spells_has_enough_stamina ( signskill ) && ( is_holding_sword_spells() || GetMagicVigil().filling_custom_spell_book ) ) || stam_hack )
		//{
			spell_name = 'ephemeral_blades';
			allow = true;
		//}
		//else
		//{
		//	thePlayer.SoundEvent("gui_no_stamina");
		//	allow = false;
		//}
	}
	else
	{
		alt = 0;
		signskill = S_Magic_4;
		act_signtype = ST_Quen;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'storm_slow';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	
	return allow && state_n != '';
}

function Spells_get_spell_info_general_by_item_ClearHorizon( signtype : ESignType, item_name:name, out spell_name:name, out signskill:ESkill, out alternate:bool, out act_signtype:ESignType, out alt:int, out state_n:name, optional sign_hack : string, optional stam_hack : bool ) : bool
{
	var allow	: bool;
	
	state_n = 'ClearHorizonSpell';

	if ( signtype == ST_Axii )
	{	
		alt = 0;
		signskill = S_Magic_5;
		act_signtype = ST_Axii;
		
		//if ( ( spells_has_enough_stamina ( signskill ) && ( is_holding_sword_spells() || GetMagicVigil().filling_custom_spell_book ) ) || stam_hack )
		//{
			spell_name = 'hitokiri';
			allow = true;
		//}
		//else
		//{
		//	thePlayer.SoundEvent("gui_no_stamina");
		//	allow = false;
		//}
	}
	else 
	if ( signtype == ST_Igni )
	{	
		alt = 0;
		signskill = S_Magic_5;
		act_signtype = ST_Igni;
		
		if ( ( spells_has_enough_stamina ( signskill ) && ( is_holding_sword_spells() || GetMagicVigil().filling_custom_spell_book ) ) || stam_hack )
		{
			spell_name = 'blade_of_ulacile';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Aard )
	{	
		alt = 0;
		signskill = S_Magic_4;
		act_signtype = ST_Aard;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'hook_spell';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else
	{
		alt = 0;
		signskill = S_Magic_4;
		act_signtype = ST_Quen;
		
		if ( ( spells_has_enough_stamina ( signskill ) && !thePlayer.IsInCombat() ) || stam_hack )
		{
			spell_name = 'invisibility_spell';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	
	return allow && state_n != '';
}

function Spells_get_spell_info_general_by_item_OldGods( signtype : ESignType, item_name:name, out spell_name:name, out signskill:ESkill, out alternate:bool, out act_signtype:ESignType, out alt:int, out state_n:name, optional sign_hack : string, optional stam_hack : bool ) : bool
{
	var allow	: bool;
	
	state_n = 'OldGodsSpells';

	if ( signtype == ST_Yrden )
	{	
		alt = 1;
		signskill = S_Magic_3;
		act_signtype = ST_Yrden;
		
		if ( !thePlayer.IsInInterior() )
		{
			if ( spells_has_enough_stamina ( signskill ) || stam_hack )
			{
				spell_name = 'old_gods_storm';
				allow = true;
			}
			else
			{
				thePlayer.SoundEvent("gui_no_stamina");
				allow = false;
			}
		}
		else
		{
			theGame.GetGuiManager().ShowNotification( GetLocStringByKeyExt( "menu_cannot_perform_action_here" ),, true );
		}
	}
	else 
	if ( signtype == ST_Quen )
	{	
		alt = 0;
		signskill = S_Magic_2;
		act_signtype = ST_Quen;
		
		if ( ( spells_has_enough_stamina ( signskill ) && ( is_holding_sword_spells() || GetMagicVigil().filling_custom_spell_book ) ) || stam_hack )
		{
			spell_name = 'ardent';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Igni )
	{	
		alt = 1;
		alternate = true;
		act_signtype = ST_Igni;
		signskill = S_Magic_s02;
		spell_name = 'old_gods_stream';
		allow = true;
	}
	else 
	if ( signtype == ST_Axii )
	{	
		alt = 0;
		signskill = S_Magic_5;
		act_signtype = ST_Axii;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			thePlayer.SetBehaviorVariable( 'axiiResisted', 0.f );
			thePlayer.SetBehaviorVariable( 'bStopSign', 0.f );
			thePlayer.SetBehaviorVariable( 'bSignUpgrade', 1.f );
			spell_name = 'sunspear';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	else 
	if ( signtype == ST_Aard )
	{	
		alt = 1;
		signskill = S_Magic_1;
		act_signtype = ST_Aard;
		
		if ( spells_has_enough_stamina ( signskill ) || stam_hack )
		{
			spell_name = 'electric_blast';
			allow = true;
		}
		else
		{
			thePlayer.SoundEvent("gui_no_stamina");
			allow = false;
		}
	}
	
	return allow && state_n != '';
}

function Spells_get_spell_info_general_by_item_Lukatiel( signtype : ESignType, item_name:name, out spell_name:name, out signskill:ESkill, out alternate:bool, out act_signtype:ESignType, out alt:int, out state_n:name, optional sign_hack : string, optional stam_hack : bool ) : bool
{
	var allow	: bool;
	
	if ( /*!GetMagicVigil().is_in_custom_anim &&*/ is_holding_sword_spells() || GetMagicVigil().filling_custom_spell_book )
	{
		state_n = 'SwordRingSpells';
		
		if ( !thePlayer.HasBuff( EET_LukatielSword ) || GetMagicVigil().filling_custom_spell_book )
		{
			if ( spells_has_enough_stamina_custom ( 50 ) )
			{
				spell_name = 'lukatiel_sword';
				allow = true;
			}
			else
			{
				thePlayer.SoundEvent("gui_no_stamina");
				allow = false;
			}
		}
		else
		{
			if ( signtype == ST_Yrden )
			{	
				alt = 0;
				signskill = S_Magic_3;
				act_signtype = ST_Axii;
				
				if ( spells_has_enough_stamina_sword ( signskill ) )
				{
					spell_name = 'sword_yrden_cone';
					allow = true;
				}
				else
				{
					thePlayer.SoundEvent("gui_no_stamina");
					allow = false;
				}
			}
			else 
			if ( signtype == ST_Quen )
			{	
				alt = 0;
				signskill = S_Magic_4;
				act_signtype = ST_Axii;
				
				if ( spells_has_enough_stamina_sword ( signskill ) )
				{
					spell_name = 'sword_quen_cone';
					allow = true;
				}
				else
				{
					thePlayer.SoundEvent("gui_no_stamina");
					allow = false;
				}
			}
			else 
			if ( signtype == ST_Igni )
			{	
				alt = 0;
				signskill = S_Magic_2;
				act_signtype = ST_Axii;
				
				if ( spells_has_enough_stamina_sword ( signskill ) )
				{
					spell_name = 'sword_igni_cone';
					allow = true;
				}
				else
				{
					thePlayer.SoundEvent("gui_no_stamina");
					allow = false;
				}
			}
			else 
			if ( signtype == ST_Axii )
			{	
				alt = 0;
				signskill = S_Magic_5;
				act_signtype = ST_Axii;
				
				if ( spells_has_enough_stamina_sword ( signskill ) )
				{
					spell_name = 'sword_axii_cone';
					allow = true;
				}
				else
				{
					thePlayer.SoundEvent("gui_no_stamina");
					allow = false;
				}
			}
			else 
			if ( signtype == ST_Aard )
			{	
				alt = 0;
				signskill = S_Magic_1;
				act_signtype = ST_Axii;
				
				if ( spells_has_enough_stamina_sword ( signskill ) )
				{
					spell_name = 'sword_aard_cone';
					allow = true;
				}
				else
				{
					thePlayer.SoundEvent("gui_no_stamina");
					allow = false;
				}
			}
		}
	}
	
	return allow && state_n != '';
}