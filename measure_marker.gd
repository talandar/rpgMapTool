class_name MeasureMarker extends Line2D

signal distanceChange(lineLength: float)

func resetMeasurement():
	clear_points()
	distanceChange.emit(0)
	
func addMeasurePoint(location: Vector2):
	add_point(location)
	
	var sum:float = 0.0
	var last = points.get(0)
	for i in range(1,points.size()):
		var new = points.get(i)
		sum+=new.distance_to(last)
		last = new
	distanceChange.emit(sum)
