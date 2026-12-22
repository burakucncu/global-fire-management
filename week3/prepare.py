import csv, json, sys, itertools, math, hashlib
from datetime import datetime, timezone
from pathlib import Path
from shapely import STRtree, Point, prepare
from shapely.geometry import shape
from pyproj import Geod, Transformer

boundary, *files = map(Path,sys.argv[1:])
assert files, "Pass a country GeoJSON and one or more FIRMS CSV files"
features=json.loads(boundary.read_text())['features']
polys=[shape(f['geometry']) for f in features]
tree=STRtree(polys)
for p in polys: prepare(p)
def region(x,y):
    point=Point(x,y)
    ids=[i for i in tree.query(point) if polys[i].covers(point)]
    if len(ids)!=1: return ('Unassigned','Unassigned')
    props=features[ids[0]]['properties']
    return props['ADMIN'],props['CONTINENT']

def records():
    for f in files:
        print(f.name,hashlib.sha256(f.read_bytes()).hexdigest())
        with f.open(encoding='utf-8-sig') as stream:
            for d in csv.DictReader(stream):
                x,y=float(d['longitude']),float(d['latitude'])
                assert -180<=x<=180 and -90<=y<=90
                assert d['satellite'].upper() in ('N20','NOAA-20','J1')
                t=datetime.strptime(d['acq_date']+' '+d['acq_time'].zfill(4),'%Y-%m-%d %H%M').replace(tzinfo=timezone.utc)
                yield t,x,y,d['satellite'],d['version'],d['confidence']
geod=Geod(ellps='WGS84')
xyz=Transformer.from_crs(4979,4978,always_xy=True)
grid={}
groups=[]
points=[]
seen=set()
for t,x,y,s,v,c in sorted(records()):
    key=f'{s}/{t.isoformat()}/{x}/{y}'
    if key in seen: continue
    seen.add(key)
    cell=tuple(math.floor(a/1000) for a in xyz.transform(x,y,0))
    options=[]
    for delta in itertools.product((-1,0,1),repeat=3):
        for i in grid.get(tuple(a+b for a,b in zip(cell,delta)),()):
            _,a,b,start,*_=groups[i]
            if (t-start).total_seconds()>21600: continue
            dist=geod.inv(a,b,x,y)[2]
            if dist<=1000: options.append((dist,i))
    country,continent=region(x,y)
    if options:
        i=min(options)[1]
        if country!=groups[i][4] and 'Unassigned' not in (country,groups[i][4]): groups[i][-1]=True
    else:
        i=len(groups)
        groups.append([100001+i,x,y,t,country,continent,False])
        grid.setdefault(cell,[]).append(i)
    points.append((100001+len(points),100001+i,key,s,v,t,x,y,c))
def literal(a):
    if isinstance(a,datetime): a=a.isoformat()
    if isinstance(a,str):return "'"+a.replace("'","''")+"'"
    return str(a)
with open('observations.sql','w') as out:
    for table,rows in [('raw_event',groups),('raw_point',points)]:
        for i in range(0,len(rows),500):
            out.write('INSERT INTO '+table+' VALUES '+',\n'.join('('+','.join(map(literal,row))+')' for row in rows[i:i+500])+';\n')
print(len(points),'unique observations',len(groups),'candidates',sum(g[-1] for g in groups),'cross-border')
