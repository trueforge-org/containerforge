import cadquery as cq
from cq_server.ui import show_object

result = cq.Workplane("XY").box(10, 20, 5)
show_object(result)
