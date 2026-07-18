//%attributes = {"shared":true}
// Open the gallery: eight activity indicators, all looping at once.
#DECLARE

var $window : Integer
$window:=Open form window("Gallery"; Plain form window; Horizontally centered; Vertically centered)
DIALOG("Gallery")
CLOSE WINDOW($window)
