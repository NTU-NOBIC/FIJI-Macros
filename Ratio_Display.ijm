//a macro to display a pseudocolour ratiometric image of ration of intensities in 2 channels of an image
//pseudocolour represents ratio, intensity scales as the sum of the two channels
//by Radek Machan, NOBIC, NTU, https://www.nobic.sg/index.html

macro "RatioDisplay"{
	getDimensions(width, height, channels, slices, frames);
	Orig = getImageID();
	CorrectChan = false; //Check whether channles have been selected correctly (not larger than number of channels in the image
	//user settings dialogue
	Dialog.create("Settings");
	Dialog.addMessage("select channels to display ratio A/B");
	Dialog.addNumber("number of channel A:",1); //select 1st channel 
	Dialog.addNumber("number of channel B:",2); //select 2nd channel
	Dialog.show();

	if (channels < 2) {
		Dialog.addMessage("At least 2 channels needed");
		Dialog.show();
	} else {

		while (!CorrectChan) {
			ChanA = Dialog.getNumber;	
			ChanB = Dialog.getNumber;
	
			if (ChanA > channels || ChanB > channels) {
				Dialog.addMessage("Wrongly selected channel, larger than number of channels");
				Dialog.show();
			} else CorrectChan = true;
		}
			
		if (CorrectChan) {
			setBatchMode("hide");
			
			selectImage(Orig);
			Stack.setChannel(ChanA);
			run("Duplicate...", " ");
			ImA = getImageID();
			selectImage(Orig);
			Stack.setChannel(ChanB);
			run("Duplicate...", " ");
			ImB = getImageID();
			
			imageCalculator("Divide create 32-bit", ImA, ImB);
			rename("Ratio");
			run("Spectrum");
			run("Duplicate...", " ");
			Ratio = getImageID();
			run("RGB Color");
			run("Duplicate...", " ");
			rename("Display");
			Display = getImageID();		
			
			imageCalculator("Add create 32-bit", ImA, ImB);
			Int = getImageID();
			getStatistics(area, mean, min, max, std, histogram);
			norm = (max - min);
			run("Subtract...", "value="+min);
			run("Divide...", "value="+norm);
			
			for (i = 0; i < width; i++) {
				for (j = 0; j < height; j++) {
					selectImage(Int);
			        int = getPixel(i, j);
					selectImage(Ratio);
					col = getPixel(i, j);
					red = (col>>16)&0xff;  // extract red byte (bits 23-17)
			        green = (col>>8)&0xff; // extract green byte (bits 15-8)
			        blue = col&0xff;       // extract blue byte (bits 7-0)
			        red = int*red;
			        green = int*green;
			        blue = int*blue;
			        DispStr = ""+ hexpad(red) + "" + hexpad(green) + "" + hexpad(blue);
			        //print(DispStr);
			        DispInt = parseInt(DispStr, 16);
			        //print(DispInt);
			        selectImage(Display);
			        setPixel(i, j, DispInt);
				}
			}
			selectImage(ImA);
			close();
			selectImage(ImB);
			close();
			selectImage(Int);
			close();
			selectImage(Ratio);
			close();
			setBatchMode("exit and display");
		}
}

function hexpad(a) {
	hnum = IJ.pad(toHex(a),2);
	hestr = toString(hnum);
    return hestr;
}
