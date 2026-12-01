package tools;

enum abstract GlobalCompositeOperation(String) to String {
	var Default = "source-over";
	var SourceOver = "source-over";
	//
	var SourceIn = "source-in";
	var Overlap = "source-in";
	//
	var DestinationOver = "destination-over";
	var Behind = "destination-over";
	//
	var DestinationOut = "destination-out";
	var Subtract = "destination-out";
	//
}