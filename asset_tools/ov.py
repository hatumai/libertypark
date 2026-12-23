import duckdb,sys
from concurrent.futures import ThreadPoolExecutor
R="s3://overturemaps-us-west-2/release/2026-12-16.0"
jobs={"land_use":"theme=base/type=land_use","land":"theme=base/type=land","water":"theme=base/type=water","infra":"theme=base/type=infrastructure","seg":"theme=transportation/type=segment","bld":"theme=buildings/type=building","place":"theme=places/type=place"}
def f(kv):
    n,p=kv
    try:
        c=duckdb.connect();c.sql("install httpfs;load httpfs;install spatial;load spatial;set s3_region='us-west-2'")
        c.sql(f"copy (select * exclude(geometry), ST_AsText(geometry) wkt from read_parquet('{R}/{p}/*',hive_partitioning=1) where bbox.xmin<-111.8705 and bbox.xmax>-111.8780 and bbox.ymin<40.7510 and bbox.ymax>40.7405) to '/home/user/dl/ov/{n}.json' (format json)")
        return n,"ok"
    except Exception as e: return n,str(e)[:300]
with ThreadPoolExecutor(7) as ex:
    for r in ex.map(f,jobs.items()): print(r,flush=True)
