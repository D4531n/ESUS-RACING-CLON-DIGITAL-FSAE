"""Lee el STEP de los brazos de suspension y guarda cada pieza con su posicion, esferas y cilindros en el sistema del auto (mm)."""
import json, sys
from OCP.STEPCAFControl import STEPCAFControl_Reader
from OCP.TDocStd import TDocStd_Document
from OCP.TCollection import TCollection_ExtendedString
from OCP.TDataStd import TDataStd_Name
from OCP.TDF import TDF_LabelSequence, TDF_Label
from OCP.XCAFDoc import XCAFDoc_DocumentTool, XCAFDoc_ShapeTool
from OCP.TopLoc import TopLoc_Location
from OCP.TopExp import TopExp_Explorer
from OCP.TopAbs import TopAbs_FACE, TopAbs_SOLID
from OCP.TopoDS import TopoDS
from OCP.BRepAdaptor import BRepAdaptor_Surface
from OCP.GeomAbs import GeomAbs_Cylinder, GeomAbs_Sphere, GeomAbs_Torus
from OCP.Bnd import Bnd_Box
from OCP.BRepBndLib import BRepBndLib
from OCP.GProp import GProp_GProps
from OCP.BRepGProp import BRepGProp
def nombre(l):
    a = TDataStd_Name(); return a.Get().ToExtString() if l.FindAttribute(TDataStd_Name.GetID_s(), a) else '?'
def hojas(l, loc, ruta, sal):
    T = XCAFDoc_ShapeTool; r = TDF_Label(); n = nombre(l); loc = loc.Multiplied(T.GetLocation_s(l)); b = l
    if T.IsReference_s(l) and T.GetReferredShape_s(l, r): b = r
    ruta = ruta+[n if not n.startswith(('NAUO','?')) else nombre(b)]
    if T.IsAssembly_s(b):
        c = TDF_LabelSequence(); T.GetComponents_s(b, c)
        for i in range(1, c.Length()+1): hojas(c.Value(i), loc, ruta, sal)
        if c.Length(): return
    s = T.GetShape_s(b)
    if s.IsNull(): return
    sal.append((ruta, s.Moved(loc) if not T.IsReference_s(l) else s.Located(loc)))
d = TDocStd_Document(TCollection_ExtendedString('x')); R = STEPCAFControl_Reader(); R.SetNameMode(True); R.ReadFile(sys.argv[1]); R.Transfer(d)
st = XCAFDoc_DocumentTool.ShapeTool_s(d.Main()); q = TDF_LabelSequence(); st.GetFreeShapes(q); S = []
for i in range(1, q.Length()+1): hojas(q.Value(i), TopLoc_Location(), [], S)
p3 = lambda p: [round(p.X(), 2), round(p.Y(), 2), round(p.Z(), 2)]
out = []
for ruta, s in S:
    e = TopExp_Explorer(s, TopAbs_SOLID); k = 0
    while e.More():
        b = Bnd_Box(); BRepBndLib.Add_s(e.Current(), b); g = GProp_GProps(); BRepGProp.VolumeProperties_s(e.Current(), g)
        m = b.Get(); o = dict(pieza='/'.join(ruta), solido=k, caja=[round(x, 1) for x in m], vol_cm3=round(g.Mass()/1000, 2), cm=p3(g.CentreOfMass()), esferas=[], cilindros=[])
        f = TopExp_Explorer(e.Current(), TopAbs_FACE)
        while f.More():
            a = BRepAdaptor_Surface(TopoDS.Face_s(f.Current())); t = a.GetType()
            if t == GeomAbs_Sphere: w = a.Sphere(); o['esferas'].append([p3(w.Location()), round(w.Radius(), 2)])
            elif t == GeomAbs_Cylinder: w = a.Cylinder(); x = w.Axis().Direction(); o['cilindros'].append([p3(w.Axis().Location()), [round(x.X(), 4), round(x.Y(), 4), round(x.Z(), 4)], round(w.Radius(), 2)])
            f.Next()
        out.append(o); k += 1; e.Next()
json.dump(out, open(sys.argv[2], 'w', encoding='utf-8'), ensure_ascii=False); print(len(S), 'piezas', len(out), 'solidos')
