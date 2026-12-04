//a macro to draw intensity profile plots of all channels in a multi-channel image in a single figure
//by Radek Machan, NOBIC, NTU, https://www.nobic.sg/index.html

macro "MultiChannelProfile... [7]" {
	linewidth = 2.0; //weight of the lines in the plot
	
	Orim = getImageID();
	sele = selectionType();
	if (sele == 0 || sele == 5) setBatchMode("hide");
	else {
		exit("No valid selection");
	}
	getDimensions(width, height, ChaN, slices, frames);
	Chaname = newArray(ChaN);
	Chlut = newArray(ChaN);
	
	for (i = 1; i < ChaN+1; i++) {
		selectImage(Orim);
		Stack.setChannel(i);
		Chaname[i] = getInfo("slice.label");
		Chlut[i] = LUTud();
		run("Plot Profile");
		Iname = getInfo("image.title");
		stumber = toString(i);
		rename(Iname + "-" + stumber);		
	}
	
	rename(Iname);
	Legendary = Chaname[ChaN];
	Plot.setStyle(0, Chlut[ChaN] + ",none,"+linewidth+",Line");
	
	for (i = 1; i < ChaN; i++) {
		plumber = toString(ChaN-i);
		selectWindow(Iname + "-" + plumber);
		Plot.setStyle(0, Chlut[ChaN-i] + ",none,"+linewidth+",Line");
		selectWindow(Iname);
		Plot.addFromPlot(Iname + "-" + plumber,0);
		selectWindow(Iname + "-" + plumber);
		close();
		selectWindow(Iname);
		Legendary = Legendary + "\n" + Chaname[ChaN-i];
	}
	
	Plot.addLegend(Legendary, "Auto");
	Plot.setLimitsToFit();
	setBatchMode("exit and display");
}

function LUTud() {
	getLut(reds, greens, blues);
	Hlut = "#" + hexpad(100) + ""+ hexpad(reds[reds.length-1]) + "" + hexpad(greens[greens.length-1]) + "" + hexpad(blues[blues.length-1]);
	if (endsWith(Hlut, "ffffff")) Hlut = "#000000";
	return Hlut;
}

function hexpad(a) {
	hnum = IJ.pad(toHex(a),2);
	hestr = toString(hnum);
    return hestr;
}
