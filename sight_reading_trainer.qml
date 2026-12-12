//=============================================================================
//  Sight Reading Trainer Plugin
//  
//  Allows to create random notes to train sight reading.
//  Find it at: https://musescore.org/en/project/sight-reading-trainer and 
//  GitHub: https://github.com/kspgh/sight-reading-trainer
//  
//
//  Version: 1.0.6
//	- Corrected the title of the training score from "Site Reading Trainer" to "Sight Reading Trainer"
//
//  Version: 1.0.5
//	- added Element.TIMESIG to indicate that measures are in 4/4
//	- added support <.> notes
//
//
//  Version: 1.0.4
//  - configuration appears as composer. This helps to reproduce a radom score with the same configuration if one saves the score
//
//  Version: 1.0.3
//  - fixed issue: https://musescore.org/en/node/328538
//
//  Version: 1.0.2
//  - fixed another bug with training level control
//  - display the version on top of the dialog
//  - fixed an issue with the last Training level info label
//
//  Version: 1.0.1
//  - Bugfix: https://musescore.org/en/node/328541
//
//  Version: 1.0.0
//  - initial Version
//
//  Todo:
//  - add more levels and structure in a way that complexity raises reasonably
//  - add .-notes 
//  - improve UI for selecting note range
//  - known bug: tempo cannot be changed after training score is created within Musescore by changing the value
//  - add auto transpose into various key's
//  - known bug: Musescore does not create a bass clef when newscore is called with "piano" or "grand-piano"
//
//
//  Copyright (C) 2022 Karsten Spriestersbach
//                Thanks to jeetee for support with tempo changes
//=============================================================================
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window

import MuseScore
import FileIO 3.0

MuseScore {
	menuPath: "Plugins.SightReadingTrainer"
	version: "1.0.6"
	description: qsTr("Creates random notes and rests to train sight reading")
	pluginType: "dialog"
	requiresScore: false
	id: 'pluginId'

	width: 400
	height: 900

	function createNoteSet(minNoteInt, maxNoteInt){
				   //C	D   E   F   G   A   B
		var cdur = [ 0, 2,  4,  5,  7,  9, 11 ];
		var octave = -1;
		var cMajAll = new Array();
		for(var k=0; k < (88-48); k++){
			if(0 == (k % 7)){
				octave++;
			}
			cMajAll[k] = cdur[(k % 7)] + 48 + (octave * 12);
			//console.log("octave: " + octave);
		}
		console.log("cMajAll length: " + cMajAll.length);
		console.log("cMajAll: " + cMajAll);
		
		var noteSet = new Array();
		var start = 0;
		var stop = 0;
		for(var l = 0; l< cMajAll.length; l++){
			if((0 == start) && (minNoteInt <= cMajAll[l])){
				start = l;
			}
			if((0 == stop) && (maxNoteInt <= cMajAll[l])){
				stop = l;
			}
		}
		// console.log("start: " + start);
		// console.log("stop: " + stop);
		
		if(onlyCmajCB.checked){
			console.log("only Cmaj");
			for(var i = 0; i < (stop - start); i++){
				noteSet[i] = cMajAll[i + start];
			}
			
		}else{
			console.log("all notes");
			for(var j = 0; j< (maxNoteInt - minNoteInt); j++){
				noteSet[j] = j + minNoteInt;
			}
		}
		console.log("noteSet: " + noteSet);
		return noteSet;
	}

     
	function getFloatFromInput(input)
	{
		var value = input.text;
		if (value == "") {
			  value = input.placeholderText;
		}
		return parseFloat(value);
	}

	function getIntFromInput(input)
	{
		var value = input.text;
		if (value == "") {
			  value = input.placeholderText;
		}
		return parseInt(value);
	}

	function getTempoFromInput(input)
	{
		return getFloatFromInput(input);// / 60;
	}
	
	FileIO {
		id: scoreFile
		onError: function(msg){ console.log(msg) }
	}

	Settings {
		id: settings
		category: "siteReadingTrainer"
		property alias scoreType: scoreType.currentIndex
		property alias bpmValue: bpmValue.text
		property alias numMeasures: numMeasures.text
		property alias countInCB: countInCB.checked
		property alias wholeNoteCB: wholeNoteCB.checked
		property alias halfNoteCB: halfNoteCB.checked
		property alias quarterNoteCB: quarterNoteCB.checked
		property alias eightsNoteCB: eightsNoteCB.checked
		property alias sixteenthNoteCB: sixteenthNoteCB.checked
		property alias maxRestsInput: maxRestsInput.text
		property alias wholeRestCB: wholeRestCB.checked
		property alias halfRestCB: halfRestCB.checked
		property alias quarterRestCB: quarterRestCB.checked
		property alias eightsRestCB: eightsRestCB.checked
		property alias sixteenthRestCB: sixteenthRestCB.checked
		property alias onlyCmajCB: onlyCmajCB.checked
		property alias maxNote: maxNote.text
		property alias minNote: minNote.text
		property alias trainingLevel: trainingLevel.currentIndex
		property alias trainingLevelLabel: trainingLevelLabel.text

	}


    onRun: {
		if ((mscoreMajorVersion == 3) && (mscoreMinorVersion == 0) && (mscoreUpdateVersion < 5)) {
			console.log(qsTr("Unsupported MuseScore version.\nTempoChanges needs v3.0.5 or above.\n"));
            quit();
            return;
		}
	}
	
	function resetToDefaultConfig(){
		bpmValue.text = "50";
		numMeasures.text = "4";
		countInCB.checked = true;
		wholeNoteCB.checked = true;
		halfNoteCB.checked = true;
		quarterNoteCB.checked = true;
		eightsNoteCB.checked = true;
		sixteenthNoteCB.checked = true;
		maxRestsInput.text = "1";
		wholeRestCB.checked = true;
		halfRestCB.checked = true;
		quarterRestCB.checked = true;
		eightsRestCB.checked = true;
		sixteenthRestCB.checked = true;
		onlyCmajCB.checked = true;
		maxNote.text = "73";
		minNote.text = "48";
		trainingLevel.currentIndex = 0;
	}
	
	function resetTrainingLevel(){
		if(0 != trainingLevel.currentIndex){
			trainingLevelLabel.text = "Training Level: Last level: " + (trainingLevel.currentIndex + 1);
		}
		trainingLevel.currentIndex = 0;
	}

	
	function setTrainingLevel(index){
		console.log("setTrainingLevel: " + index);
		var C4 = 60;
		var D4 = 62;
		var E4 = 64;
		var F4 = 65;
		var G4 = 67;
		var A4 = 69;
		var B4 = 71;
		var octave = 12;
		
		if(0 == index){
			
		} else if(1 == index){
			bpmValue.text = "50";
			numMeasures.text = "16";
			countInCB.checked = true;
			wholeNoteCB.checked = true;
			halfNoteCB.checked = true;
			quarterNoteCB.checked = false;
			eightsNoteCB.checked = false;
			sixteenthNoteCB.checked = false;
			maxRestsInput.text = "1";
			wholeRestCB.checked = false;
			halfRestCB.checked = false;
			quarterRestCB.checked = false;
			eightsRestCB.checked = false;
			sixteenthRestCB.checked = false;
			onlyCmajCB.checked = true;
			maxNote.text = ""+D4;
			minNote.text = ""+C4;

		} else if(2 == index){
			bpmValue.text = "50";
			numMeasures.text = "16";
			countInCB.checked = true;
			wholeNoteCB.checked = true;
			halfNoteCB.checked = true;
			quarterNoteCB.checked = false;
			eightsNoteCB.checked = false;
			sixteenthNoteCB.checked = false;
			maxRestsInput.text = "1";
			wholeRestCB.checked = false;
			halfRestCB.checked = false;
			quarterRestCB.checked = false;
			eightsRestCB.checked = false;
			sixteenthRestCB.checked = false;
			onlyCmajCB.checked = true;
			maxNote.text = ""+E4;
			minNote.text = ""+C4;

		} else if(3 == index){
			bpmValue.text = "50";
			numMeasures.text = "16";
			countInCB.checked = true;
			wholeNoteCB.checked = true;
			halfNoteCB.checked = true;
			quarterNoteCB.checked = false;
			eightsNoteCB.checked = false;
			sixteenthNoteCB.checked = false;
			maxRestsInput.text = "1";
			wholeRestCB.checked = false;
			halfRestCB.checked = false;
			quarterRestCB.checked = false;
			eightsRestCB.checked = false;
			sixteenthRestCB.checked = false;
			onlyCmajCB.checked = true;
			maxNote.text = ""+F4;
			minNote.text = ""+C4;

		} else if(4 == index){
			bpmValue.text = "50";
			numMeasures.text = "16";
			countInCB.checked = true;
			wholeNoteCB.checked = true;
			halfNoteCB.checked = true;
			quarterNoteCB.checked = false;
			eightsNoteCB.checked = false;
			sixteenthNoteCB.checked = false;
			maxRestsInput.text = "1";
			wholeRestCB.checked = false;
			halfRestCB.checked = false;
			quarterRestCB.checked = false;
			eightsRestCB.checked = false;
			sixteenthRestCB.checked = false;
			onlyCmajCB.checked = true;
			maxNote.text = ""+G4;
			minNote.text = ""+C4;

		} else if(5 == index){
			bpmValue.text = "50";
			numMeasures.text = "16";
			countInCB.checked = true;
			wholeNoteCB.checked = true;
			halfNoteCB.checked = true;
			quarterNoteCB.checked = false;
			eightsNoteCB.checked = false;
			sixteenthNoteCB.checked = false;
			maxRestsInput.text = "1";
			wholeRestCB.checked = false;
			halfRestCB.checked = false;
			quarterRestCB.checked = false;
			eightsRestCB.checked = false;
			sixteenthRestCB.checked = false;
			onlyCmajCB.checked = true;
			maxNote.text = ""+A4;
			minNote.text = ""+C4;

		} else if(6 == index){
			bpmValue.text = "50";
			numMeasures.text = "16";
			countInCB.checked = true;
			wholeNoteCB.checked = true;
			halfNoteCB.checked = true;
			quarterNoteCB.checked = false;
			eightsNoteCB.checked = false;
			sixteenthNoteCB.checked = false;
			maxRestsInput.text = "1";
			wholeRestCB.checked = false;
			halfRestCB.checked = false;
			quarterRestCB.checked = false;
			eightsRestCB.checked = false;
			sixteenthRestCB.checked = false;
			onlyCmajCB.checked = true;
			maxNote.text = ""+B4;
			minNote.text = ""+C4;

		} else if(7 == index){
			bpmValue.text = "50";
			numMeasures.text = "16";
			countInCB.checked = true;
			wholeNoteCB.checked = true;
			halfNoteCB.checked = true;
			quarterNoteCB.checked = false;
			eightsNoteCB.checked = false;
			sixteenthNoteCB.checked = false;
			maxRestsInput.text = "1";
			wholeRestCB.checked = false;
			halfRestCB.checked = false;
			quarterRestCB.checked = false;
			eightsRestCB.checked = false;
			sixteenthRestCB.checked = false;
			onlyCmajCB.checked = true;
			maxNote.text = ""+(C4 + octave);
			minNote.text = ""+C4;

		} else if(8 == index){
			bpmValue.text = "50";
			numMeasures.text = "16";
			countInCB.checked = true;
			wholeNoteCB.checked = true;
			halfNoteCB.checked = true;
			quarterNoteCB.checked = false;
			eightsNoteCB.checked = false;
			sixteenthNoteCB.checked = false;
			maxRestsInput.text = "1";
			wholeRestCB.checked = false;
			halfRestCB.checked = false;
			quarterRestCB.checked = false;
			eightsRestCB.checked = false;
			sixteenthRestCB.checked = false;
			onlyCmajCB.checked = true;
			maxNote.text = "" + (D4 + octave);
			minNote.text = "" + C4;

		} else if(9 == index){
			bpmValue.text = "50";
			numMeasures.text = "16";
			countInCB.checked = true;
			wholeNoteCB.checked = true;
			halfNoteCB.checked = true;
			quarterNoteCB.checked = false;
			eightsNoteCB.checked = false;
			sixteenthNoteCB.checked = false;
			maxRestsInput.text = "1";
			wholeRestCB.checked = false;
			halfRestCB.checked = false;
			quarterRestCB.checked = false;
			eightsRestCB.checked = false;
			sixteenthRestCB.checked = false;
			onlyCmajCB.checked = true;
			maxNote.text = "" + (E4 + octave);
			minNote.text = "" + C4;

		} else if(10 == index){
			bpmValue.text = "50";
			numMeasures.text = "16";
			countInCB.checked = true;
			wholeNoteCB.checked = true;
			halfNoteCB.checked = true;
			quarterNoteCB.checked = false;
			eightsNoteCB.checked = false;
			sixteenthNoteCB.checked = false;
			maxRestsInput.text = "1";
			wholeRestCB.checked = false;
			halfRestCB.checked = false;
			quarterRestCB.checked = false;
			eightsRestCB.checked = false;
			sixteenthRestCB.checked = false;
			onlyCmajCB.checked = true;
			maxNote.text = "" + (F4 + octave);
			minNote.text = "" + C4;

		} else if(11 == index){
			bpmValue.text = "50";
			numMeasures.text = "16";
			countInCB.checked = true;
			wholeNoteCB.checked = true;
			halfNoteCB.checked = true;
			quarterNoteCB.checked = false;
			eightsNoteCB.checked = false;
			sixteenthNoteCB.checked = false;
			maxRestsInput.text = "1";
			wholeRestCB.checked = false;
			halfRestCB.checked = false;
			quarterRestCB.checked = false;
			eightsRestCB.checked = false;
			sixteenthRestCB.checked = false;
			onlyCmajCB.checked = true;
			maxNote.text = "" + (G4 + octave);
			minNote.text = "" + C4;

		} else if(12 == index){
			bpmValue.text = "50";
			numMeasures.text = "16";
			countInCB.checked = true;
			wholeNoteCB.checked = true;
			halfNoteCB.checked = true;
			quarterNoteCB.checked = false;
			eightsNoteCB.checked = false;
			sixteenthNoteCB.checked = false;
			maxRestsInput.text = "1";
			wholeRestCB.checked = false;
			halfRestCB.checked = false;
			quarterRestCB.checked = false;
			eightsRestCB.checked = false;
			sixteenthRestCB.checked = false;
			onlyCmajCB.checked = true;
			maxNote.text = "" + (A4 + octave);
			minNote.text = "" + C4;

		} else if(13 == index){
			bpmValue.text = "50";
			numMeasures.text = "16";
			countInCB.checked = true;
			wholeNoteCB.checked = true;
			halfNoteCB.checked = true;
			quarterNoteCB.checked = false;
			eightsNoteCB.checked = false;
			sixteenthNoteCB.checked = false;
			maxRestsInput.text = "1";
			wholeRestCB.checked = false;
			halfRestCB.checked = false;
			quarterRestCB.checked = false;
			eightsRestCB.checked = false;
			sixteenthRestCB.checked = false;
			onlyCmajCB.checked = true;
			maxNote.text = "" + (C4 + octave + octave);
			minNote.text = "" + C4;
		} else if(14 == index){
			//rest training...
			bpmValue.text = "50";
			numMeasures.text = "16";
			countInCB.checked = true;
			wholeNoteCB.checked = false;
			halfNoteCB.checked = false;
			quarterNoteCB.checked = true;
			eightsNoteCB.checked = false;
			sixteenthNoteCB.checked = false;
			maxRestsInput.text = "2";
			wholeRestCB.checked = false;
			halfRestCB.checked = false;
			quarterRestCB.checked = true;
			eightsRestCB.checked = false;
			sixteenthRestCB.checked = false;
			onlyCmajCB.checked = true;
			maxNote.text = "" + D4;
			minNote.text = "" + C4;
		} else if(15 == index){
			//rest training...
			bpmValue.text = "50";
			numMeasures.text = "16";
			countInCB.checked = true;
			wholeNoteCB.checked = false;
			halfNoteCB.checked = true;
			quarterNoteCB.checked = true;
			eightsNoteCB.checked = false;
			sixteenthNoteCB.checked = false;
			maxRestsInput.text = "1";
			wholeRestCB.checked = false;
			halfRestCB.checked = true;
			quarterRestCB.checked = true;
			eightsRestCB.checked = false;
			sixteenthRestCB.checked = false;
			onlyCmajCB.checked = true;
			maxNote.text = "" + D4;
			minNote.text = "" + C4;
		} else if(16 == index){
			//rest training...
			bpmValue.text = "50";
			numMeasures.text = "16";
			countInCB.checked = true;
			wholeNoteCB.checked = false;
			halfNoteCB.checked = true;
			quarterNoteCB.checked = true;
			eightsNoteCB.checked = true;
			sixteenthNoteCB.checked = false;
			maxRestsInput.text = "1";
			wholeRestCB.checked = false;
			halfRestCB.checked = true;
			quarterRestCB.checked = true;
			eightsRestCB.checked = true;
			sixteenthRestCB.checked = false;
			onlyCmajCB.checked = true;
			maxNote.text = "" + D4;
			minNote.text = "" + C4;
		} else if(17 == index){
			// bpmValue.text = "50";
			// numMeasures.text = "16";
			// countInCB.checked = true;
			// wholeNoteCB.checked = false;
			// halfNoteCB.checked = false;
			// quarterNoteCB.checked = true;
			// eightsNoteCB.checked = false;
			// sixteenthNoteCB.checked = false;
			// maxRestsInput.text = "1";
			// wholeRestCB.checked = false;
			// halfRestCB.checked = false;
			// quarterRestCB.checked = true;
			// eightsRestCB.checked = false;
			// sixteenthRestCB.checked = false;
			// onlyCmajCB.checked = true;
			// maxNote.text = "" + D4;
			// minNote.text = "" + C4;
		} else if(18 == index){
			// bpmValue.text = "50";
			// numMeasures.text = "16";
			// countInCB.checked = true;
			// wholeNoteCB.checked = false;
			// halfNoteCB.checked = true;
			// quarterNoteCB.checked = false;
			// eightsNoteCB.checked = false;
			// sixteenthNoteCB.checked = false;
			// maxRestsInput.text = "1";
			// wholeRestCB.checked = false;
			// halfRestCB.checked = false;
			// quarterRestCB.checked = false;
			// eightsRestCB.checked = false;
			// sixteenthRestCB.checked = false;
			// onlyCmajCB.checked = true;
			// maxNote.text = "" + D4;
			// minNote.text = "" + C4;
		} else if(19 == index){
			// bpmValue.text = "50";
			// numMeasures.text = "16";
			// countInCB.checked = true;
			// wholeNoteCB.checked = false;
			// halfNoteCB.checked = true;
			// quarterNoteCB.checked = true;
			// eightsNoteCB.checked = true;
			// sixteenthNoteCB.checked = false;
			// maxRestsInput.text = "1";
			// wholeRestCB.checked = false;
			// halfRestCB.checked = false;
			// quarterRestCB.checked = false;
			// eightsRestCB.checked = false;
			// sixteenthRestCB.checked = false;
			// onlyCmajCB.checked = true;
			// maxNote.text = "" + D4;
			// minNote.text = "" + C4;
		} else if(20 == index){
			// bpmValue.text = "50";
			// numMeasures.text = "16";
			// countInCB.checked = true;
			// wholeNoteCB.checked = false;
			// halfNoteCB.checked = true;
			// quarterNoteCB.checked = true;
			// eightsNoteCB.checked = true;
			// sixteenthNoteCB.checked = false;
			// maxRestsInput.text = "1";
			// wholeRestCB.checked = false;
			// halfRestCB.checked = false;
			// quarterRestCB.checked = false;
			// eightsRestCB.checked = false;
			// sixteenthRestCB.checked = false;
			// onlyCmajCB.checked = true;
			// maxNote.text = "" + D4;
			// minNote.text = "" + C4;
		} else console.log("Error: Invalid index in Training Level");
	}

	// Config Info will be written instead of cmposer at the top of the score.
	function createConfigInfo(){
		var str = "bpm: " + bpmValue.text;
		str += "\n measures: " + numMeasures.text; 
		str += "\n countIn: " + countInCB.checked;
		str += "\n WholeNote: " + wholeNoteCB.checked;
		str += "\n halfNote: " + halfNoteCB.checked;
		str += "\n quarterNote: " + quarterNoteCB.checked;
		str += "\n eightsNote: " + eightsNoteCB.checked;
		str += "\n sixteenthNote: " + sixteenthNoteCB.checked;
		str += "\n maxRestsInput: " + maxRestsInput.text;
		str += "\n wholeRest: " + wholeRestCB.checked;
		str += "\n halfRest: " + halfRestCB.checked;
		str += "\n quarterRest: " + quarterRestCB.checked;
		str += "\n eightsRest: " + eightsRestCB.checked;
		str += "\n sixteenthRest: " + sixteenthRestCB.checked;
		str += "\n onlyCmaj: " + onlyCmajCB.checked;
		str += "\n maxNote: " + maxNote.text;
		str += "\n minNote: " + minNote.text;
		return str; 
	}

	//make sure it is always: min_const < min < max < max_const
	function validateMinMaxNote(){
		var maxNoteInt = getIntFromInput(maxNote);
		// console.log("onTextChanged:maxNoteInt: " + maxNoteInt);
		var minNoteInt = getIntFromInput(minNote);
		if(48 > minNoteInt) 
		{
			minNoteInt = 48;
			minNote.text = "" + minNoteInt;
			// console.log("onTextChanged2:minNoteInt: " + minNoteInt);
		}
		if(88 < maxNoteInt) 
		{
			maxNoteInt = 88;
			maxNote.text = "" + maxNoteInt;
			// console.log("onTextChanged2:maxNoteInt: " + maxNoteInt);
		}
		if(minNoteInt >= maxNoteInt){
			minNoteInt = maxNoteInt - 1;
		}
		maxNote.text = "" + maxNoteInt;
		minNote.text = "" + minNoteInt;
	}
	
	// MuseScore 4 cannot open a score made with newScore(), so we write a
	// MusicXML file and open that. Durations are counted in 16th notes.
	// How often each melodic interval should occur, relative to the others.
	// Index 0 is a repeated note, 1 a 2nd, 2 a 3rd ... 7 an octave, 8 anything wider.
	property var intervalWeights: [10, 40, 22, 12, 9, 3, 2, 1.5, 0.5]

	// position of a pitch on the staff (C sharp counts as C)
	function staffStep(pitch){
		var steps = [0, 0, 1, 1, 2, 3, 3, 4, 4, 5, 5, 6];
		return Math.floor(pitch / 12) * 7 + steps[pitch % 12];
	}

	// Pick an interval size by weight, then one of the notes that far from the
	// previous one. Only interval sizes that fit in the note range are considered.
	function pickPitch(noteSet, previous){
		if(undefined === previous){
			return noteSet[Math.floor(Math.random() * noteSet.length)];
		}
		var groups = {};
		for(var i = 0; i < noteSet.length; i++){
			var size = Math.min(Math.abs(staffStep(noteSet[i]) - staffStep(previous)), 8);
			if(!groups[size]) groups[size] = [];
			groups[size].push(noteSet[i]);
		}
		var sizes = Object.keys(groups);
		var total = 0;
		for(var j = 0; j < sizes.length; j++) total += intervalWeights[sizes[j]];
		var r = Math.random() * total;
		var k = 0;
		while(k < sizes.length - 1 && r >= intervalWeights[sizes[k]]){
			r -= intervalWeights[sizes[k]];
			k++;
		}
		var notes = groups[sizes[k]];
		return notes[Math.floor(Math.random() * notes.length)];
	}

	// melody remembers the previous pitch of one staff across measures
	function randomMeasure(noteSet, melody){
		var durations = [
			{ len: 16, note: wholeNoteCB.checked,     rest: wholeRestCB.checked },
			{ len: 8,  note: halfNoteCB.checked,      rest: halfRestCB.checked },
			{ len: 4,  note: quarterNoteCB.checked,   rest: quarterRestCB.checked },
			{ len: 2,  note: eightsNoteCB.checked,    rest: eightsRestCB.checked },
			{ len: 1,  note: sixteenthNoteCB.checked, rest: sixteenthRestCB.checked }
		];
		var maxRests = getFloatFromInput(maxRestsInput);
		var remaining = 16;
		var rests = 0;
		var lastWasRest = false;
		var events = [];
		while(0 < remaining){
			// no two rests in a row, and at most maxRests per measure
			var restOk = !lastWasRest && rests < maxRests;
			var choices = [];
			for(var i = 0; i < durations.length; i++){
				var d = durations[i];
				if(d.len > remaining) continue;
				if(d.note) choices.push({ len: d.len, rest: false });
				if(d.rest && restOk) choices.push({ len: d.len, rest: true });
			}
			if(0 == choices.length){
				// nothing selected fits: fill the rest of the measure with rests
				for(var f = 16; f >= 1; f /= 2){
					if(f <= remaining){
						events.push({ len: f, rest: true });
						remaining -= f;
					}
				}
				break;
			}
			var event = choices[Math.floor(Math.random() * choices.length)];
			if(!event.rest) event.pitch = melody.pitch = pickPitch(noteSet, melody.pitch);
			else rests++;
			lastWasRest = event.rest;
			remaining -= event.len;
			events.push(event);
		}
		return events;
	}

	function escapeXml(text){
		return String(text).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;");
	}

	function noteXml(event, staff){
		var types = { 16: "whole", 8: "half", 4: "quarter", 2: "eighth", 1: "16th" };
		var xml = "<note>";
		if(event.rest){
			xml += (16 == event.len) ? '<rest measure="yes"/>' : "<rest/>";
		}else{
			var steps  = ["C","C","D","D","E","F","F","G","G","A","A","B"];
			var alters = [ 0,  1,  0,  1,  0,  0,  1,  0,  1,  0,  1,  0 ];
			var pc = event.pitch % 12;
			xml += "<pitch><step>" + steps[pc] + "</step>";
			if(alters[pc]) xml += "<alter>1</alter>";
			xml += "<octave>" + (Math.floor(event.pitch / 12) - 1) + "</octave></pitch>";
		}
		xml += "<duration>" + event.len + "</duration><voice>" + (staff * 4 - 3) + "</voice>";
		xml += "<type>" + types[event.len] + "</type><staff>" + staff + "</staff></note>\n";
		return xml;
	}

	// layout: 0 = piano (both clefs), 1 = treble clef, 2 = bass clef.
	// The bass clef uses the selected note range one octave lower.
	function createMusicXml(title, layout, noteSet, measures, countIn, tempo){
		var lower = noteSet.map(function(pitch){ return pitch - 12; });
		var staves = (0 == layout) ? [noteSet, lower] : (1 == layout) ? [noteSet] : [lower];
		var clefs  = (0 == layout) ? ["G", "F"]       : (1 == layout) ? ["G"]     : ["F"];

		var xml = '<?xml version="1.0" encoding="UTF-8"?>\n<score-partwise version="4.0">\n';
		xml += "<work><work-title>" + escapeXml(title) + "</work-title></work>\n";
		xml += '<identification><creator type="composer">' + escapeXml(createConfigInfo()) + "</creator></identification>\n";
		xml += '<part-list><score-part id="P1"><part-name>Piano</part-name>';
		xml += '<score-instrument id="P1-I1"><instrument-name>Piano</instrument-name></score-instrument>';
		xml += '<midi-instrument id="P1-I1"><midi-program>1</midi-program></midi-instrument></score-part></part-list>\n';
		xml += '<part id="P1">\n';

		var melodies = [{}, {}];
		var total = countIn ? measures + 1 : measures;
		for(var m = 0; m < total; m++){
			xml += '<measure number="' + (m + 1) + '">\n';
			if(0 == m){
				xml += "<attributes><divisions>4</divisions><key><fifths>0</fifths></key>";
				xml += "<time><beats>4</beats><beat-type>4</beat-type></time>";
				xml += "<staves>" + staves.length + "</staves>";
				for(var c = 0; c < clefs.length; c++){
					xml += '<clef number="' + (c + 1) + '"><sign>' + clefs[c] + "</sign><line>" + ("G" == clefs[c] ? 2 : 4) + "</line></clef>";
				}
				xml += "</attributes>\n";
				xml += '<direction placement="above"><direction-type><metronome><beat-unit>quarter</beat-unit>';
				xml += "<per-minute>" + tempo + "</per-minute></metronome></direction-type>";
				xml += '<staff>1</staff><sound tempo="' + tempo + '"/></direction>\n';
			}
			for(var s = 0; s < staves.length; s++){
				if(0 < s) xml += "<backup><duration>16</duration></backup>\n";
				var events = (countIn && 0 == m) ? [{ len: 16, rest: true }] : randomMeasure(staves[s], melodies[s]);
				for(var e = 0; e < events.length; e++){
					xml += noteXml(events[e], s + 1);
				}
			}
			xml += "</measure>\n";
		}
		return xml + "</part>\n</score-partwise>\n";
	}

	// first unused "Sight Reading <layout> <n>" in the MuseScore scores folder
	function nextScoreName(folder, layout){
		var base = "Sight Reading " + ["Piano", "Treble", "Bass"][layout] + " ";
		for(var n = 1; ; n++){
			var used = [".musicxml", ".mscz"].some(function(ext){
				scoreFile.source = folder + base + n + ext;
				return scoreFile.exists();
			});
			if(!used) return base + n;
		}
	}

	function applySiteReadingTrainer(){
		var tempo = getTempoFromInput(bpmValue);
		var measures = getIntFromInput(numMeasures);

		validateMinMaxNote();
		var minNoteInt = getIntFromInput(minNote);
		var noteSet = createNoteSet(minNoteInt, getIntFromInput(maxNote));
		if(0 == noteSet.length) noteSet = [minNoteInt];

		var folder = scoreFile.homePath() + "/Documents/MuseScore4/Scores/";
		var layout = scoreType.currentIndex;
		var title = nextScoreName(folder, layout);
		var xml = createMusicXml(title, layout, noteSet, measures, countInCB.checked, tempo);

		var path = folder + title + ".musicxml";
		scoreFile.source = path;
		if(!scoreFile.write(xml)){
			statusLabel.text = "Could not write " + path;
			return false;
		}
		if(!readScore(path)){
			statusLabel.text = "Saved, but could not open " + path;
			return false;
		}
		return true;
	}

	GridLayout {
            id: 'mainLayout'
            anchors.fill: parent
            anchors.margins: 10
            columns: 2
			rows: 21
            focus: true
			
            // Canvas {
                  // id: canvas
                  //Layout.rowSpan: 2
                  // Layout.minimumWidth: 102
                  // Layout.minimumHeight: 102
                  // Layout.fillWidth: true
                  // Layout.fillHeight: true
                  
                  // onPaint: {
                        // var w = canvas.width;
                        // var h = canvas.height;

						// console.log("bpmValue: " + bpmValue);
						// console.log("getFloatFromInput(bpmValue): " + getFloatFromInput(bpmValue));
                        // canvasBPM.text = getFloatFromInput(bpmValue);
                        // canvasNumMeasures.text = getFloatFromInput(numMeasures);

						// console.log("onPaint");

						// var maxNoteInt = getIntFromInput(maxNote);
						// console.log("onPaint1:maxNoteInt: " + maxNoteInt);
						// var minNoteInt = getIntFromInput(minNote);
						// console.log("onPaint1:minNoteInt: " + minNoteInt);
						// if(0 > minNoteInt) 
						// {
							// minNoteInt = 0;
							// minNote.text = "" + minNoteInt;
							// console.log("onPaint2:minNoteInt: " + minNoteInt);
						// }
						// if(1 > maxNoteInt) 
						// {
							// maxNoteInt = 1;
							// maxNote.text = "" + maxNoteInt;
							// console.log("onPaint2:maxNoteInt: " + maxNoteInt);
						// }
						// if(minNoteInt > maxNoteInt){
							// minNoteInt = maxNoteInt - 1;
						// }
                  // }
				  
                  // Label {
                        // id: canvasBPM
                        // color: '#d8d8d8'
                  // }
                  // Label {
                        // id: canvasNumMeasures
                        // color: '#d8d8d8'
                  // }
				  
            // } //end of Canvas

            Label {
                  text: qsTr("Version: " + version)
				  Layout.columnSpan: 2
            }
			Label {
				text: qsTr("New score:")
			}
			ComboBox {
				id: scoreType
				model: ["Piano (both clefs)", "Treble clef", "Bass clef"]
			}
            Label {
                  text: qsTr("BPM:")
            }
            TextField {
                id: bpmValue
                placeholderText: '50'
                validator: DoubleValidator { bottom: 1;/* top: 512;*/ decimals: 1; notation: DoubleValidator.StandardNotation; }
                implicitHeight: 28
                // onTextChanged: { 
					// //canvas.requestPaint(); 
				// }
				onEditingFinished: {
					// console.log("onEditingFinished, bpmValue");
					resetTrainingLevel();
				}
				onPressed: {
					console.log("onPressed, bpmValue");
					resetTrainingLevel();
				}

				  
            }
            Label {
                  text: qsTr("Num Measures:")
            }
            TextField {
                id: numMeasures
                placeholderText: '16'
                validator: DoubleValidator { bottom: 1;/* top: 512;*/ decimals: 1; notation: DoubleValidator.StandardNotation; }
                implicitHeight: 28
                // onTextChanged: { 
					// //canvas.requestPaint(); 
				// }
				onEditingFinished: {
					// console.log("onEditingFinished, numMeasures");
					resetTrainingLevel();
				}
				onPressed: {
					console.log("onPressed, numMeasures");
					resetTrainingLevel();
				}

            }
			
			CheckBox {
				id: countInCB
				text: "Add count in measure"
				Layout.columnSpan: 2
				checked: true
				//exclusiveGroup: exclusiveGroup
				onClicked: { 
					//console.log("onClicked: countInCB"); 
					resetTrainingLevel();
				}
			}
			
            Label {
                  text: qsTr("Notes:")
				  Layout.columnSpan: 2
            }
			CheckBox {
				id: wholeNoteCB
				text: "whole"
				checked: true
				onClicked: { 
					//console.log("onClicked: wholeNoteCB"); 
					resetTrainingLevel();
				}
			}
			// ComboBox {
				// id: wholeNoteComb
				// //Layout.columnSpan: 2
				// currentIndex: 0
				// width: parent.width
				// //implicitHeight: 50
				// implicitWidth: 380
				// model: ["--whole--",
				// "whole", 
				// "whole + ."]
				// onCurrentIndexChanged: {
					// //trainingLevelLabel.text = "Training Level: Last level: " + (currentIndex+1)
					// resetTrainingLevel();
				// }
			// }
			
			CheckBox {
				id: halfNoteCB
				text: "half"
				checked: true
				onClicked: { 
					//console.log("onClicked: halfNoteCB"); 
					resetTrainingLevel();
				}
			}
			CheckBox {
				id: quarterNoteCB
				text: "quarter"
				checked: true
				onClicked: { 
					//console.log("onClicked: quarterNoteCB"); 
					resetTrainingLevel();
				}
			}
			CheckBox {
				id: eightsNoteCB
				text: "eights"
				checked: true
				onClicked: { 
					//console.log("onClicked: eightsNoteCB"); 
					resetTrainingLevel();
				}
			}
			CheckBox {
				id: sixteenthNoteCB
				text: "sixteenth"
				checked: true
				onClicked: { 
					//console.log("onClicked: sixteenthNoteCB"); 
					resetTrainingLevel();
				}
			}
			// CheckBox {
				// id: dotNoteCB
				// text: "'.'(dot) notes"
				// checked: true
				// onClicked: { 
					// //console.log("onClicked: sixteenthRestCB"); 
					// resetTrainingLevel();
				// }
			// }

		
            Label {
                  text: qsTr("Rests:")
				  Layout.columnSpan: 2
            }
			Label {
                  text: qsTr("Max Rests per Measure:")
            }
            TextField {
                id: maxRestsInput
                placeholderText: '1'
                validator: DoubleValidator { bottom: 1;/* top: 512;*/ decimals: 1; notation: DoubleValidator.StandardNotation; }
                implicitHeight: 28
                //onTextChanged: { canvas.requestPaint(); }
				onEditingFinished: {
					// console.log("onEditingFinished, maxRestsInput");
					resetTrainingLevel();
				}
				onPressed: {
					console.log("onPressed, maxRestsInput");
					resetTrainingLevel();
				}
				
            }
			CheckBox {
				id: wholeRestCB
				text: "whole"
				checked: true
				onClicked: { 
					//console.log("onClicked: wholeRestCB"); 
					resetTrainingLevel();
				}
			}
			CheckBox {
				id: halfRestCB
				text: "half"
				checked: true
				onClicked: { 
					//console.log("onClicked: halfRestCB"); 
					resetTrainingLevel();
				}
			}
			CheckBox {
				id: quarterRestCB
				text: "quarter"
				checked: true
				onClicked: { 
					//console.log("onClicked: quarterRestCB"); 
					resetTrainingLevel();
				}
			}
			CheckBox {
				id: eightsRestCB
				text: "eights"
				checked: true
				onClicked: { 
					//console.log("onClicked: eightsRestCB"); 
					resetTrainingLevel();
				}
			}
			CheckBox {
				id: sixteenthRestCB
				text: "sixteenth"
				checked: true
				onClicked: { 
					//console.log("onClicked: sixteenthRestCB"); 
					resetTrainingLevel();
				}
			}
			// CheckBox {
				// id: dotRestCB
				// text: "'.'(dot) rests"
				// checked: true
				// onClicked: { 
					// //console.log("onClicked: sixteenthRestCB"); 
					// resetTrainingLevel();
				// }
			// }
 
			// CheckBox {
				// id: augmentedDot
				// text: "dot <.>"
				// checked: true
				// //exclusiveGroup: exclusiveGroup
				// onClicked: { 
					//console.log("onClicked: sixteenthRestCB"); 
					// resetTrainingLevel();
				// }
			// }
			
			Label {
                  text: qsTr("Random Notes Set:")
				  Layout.columnSpan: 2
            }
			Label {
                  text: qsTr("(Note: min <= max!!, 47 < min < max < 89)")
				  Layout.columnSpan: 2
            }

			CheckBox {
				id: onlyCmajCB
				text: "Only Cmaj"
				Layout.columnSpan: 2
				checked: true
				//exclusiveGroup: exclusiveGroup
				onClicked: { 
					//console.log("onClicked: onlyCmajCB"); 
					resetTrainingLevel();
				}
			}

			Label {
                  text: qsTr("Max Note (C5=73):")
            }
            TextField {
				id: maxNote
				placeholderText: '72'
				validator: IntValidator { bottom: 49; top: 88;}
				implicitHeight: 28
				//                  onTextChanged: { canvas.requestPaint(); }
				// onTextChanged: { 
					// console.log("onTextChanged: maxNote");
					// resetTrainingLevel();
				// }
				onEditingFinished: {
					// console.log("onEditingFinished, maxNote");
					//resetTrainingLevel();
					validateMinMaxNote();
				}
				onPressed: {
					console.log("onPressed, maxNote");
					resetTrainingLevel();
				}
            }

			Label {
                  text: qsTr("Min Note(C3=48):")
            }
            TextField {
				id: minNote
				placeholderText: '48'
				validator: IntValidator { bottom: 48; top: 87;}
				implicitHeight: 28
				// onTextChanged: { 
					// console.log("onTextChanged: minNote");
					// resetTrainingLevel();
				// }
				onEditingFinished: {
					// console.log("onEditingFinished, minNote");
					//resetTrainingLevel();
					validateMinMaxNote();
				}
				onPressed: {
					console.log("onPressed, minNote");
					resetTrainingLevel();
				}
            }
			
			Label {
                  id: trainingLevelLabel
				  text: qsTr("Training Level: ")
				  Layout.columnSpan: 2
            }
			
			ComboBox {
				id: trainingLevel
				Layout.columnSpan: 2
				currentIndex: 0
				width: parent.width
				//implicitHeight: 50
				implicitWidth: 380
				model: ["1: user defined",
				"2: just C4, whole + half note", 
				"3: C4, D4, whole + half note", 
				"4: C4 - E4, whole + half note", 
				"5: C4 - F4, whole + half note", 
				"6: C4 - G4, whole + half note", 
				"7: C4 - A4, whole + half note", 
				"8: C4 - B4, whole + half note", 
				"9: C4 - C5, whole + half note", 
				"10: C4 - D5, whole + half note", 
				"11: C4 - E5, whole + half note", 
				"12: C4 - F5, whole + half note", 
				"13: C4 - G5, whole + half note", 
				"14: C4 - A5, whole + half note", 
				"15: C4, 4th note, 4th rest", 
				"16: C4, half/4th note, half/4th rest", 
				"17: C4, half/4th/8th note, half/4th/8th rest", 
				"18: undefined", 
				"19: undefined", 
				"20: undefined"]
				onCurrentIndexChanged: {
					//trainingLevelLabel.text = "Training Level: Last level: " + (currentIndex+1)
					setTrainingLevel(currentIndex);
				}
			}
			
            // Button {
                  // id: resetButton
                  // Layout.columnSpan: 2
                  // text: qsTranslate("PrefsDialogBase", "Reset to Default")
                  // onClicked: {
                        // resetTrainingLevel();
						// resetToDefaultConfig();
                  // }
            // }
			Label {
				id: statusLabel
				Layout.columnSpan: 2
				Layout.maximumWidth: 380
				wrapMode: Text.WordWrap
				color: "red"
			}
            Button {
                  id: applyButton
                  //Layout.columnSpan: 2
                  text: qsTranslate("PrefsDialogBase", "Create Training Sheet")
                  onClicked: {
                        if(applySiteReadingTrainer()) quit();
                  }
            }
            Button {
                  id: cancelButton
                  //Layout.columnSpan: 2
                  text: qsTranslate("PrefsDialogBase", "Exit")
                  onClicked: {
                        quit();
                  }
            }
      }

      Keys.onEscapePressed: {
            quit();
      }
      Keys.onReturnPressed: {
            if(applySiteReadingTrainer()) quit();
      }
      Keys.onEnterPressed: {
            if(applySiteReadingTrainer()) quit();
      }
	  // Keys.onPressed: {
		// console.log("event.key: " + event.key);
        // if (event.key == Qt.Key_Left) {
            // console.log("move left");
            // event.accepted = true;
        // }
	  // }
}
