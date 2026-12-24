import pyarrow.dataset as ds, pyarrow.compute as pc, pyarrow.fs as fs, json, shapely, sys, os
t=sys.argv[1]; th=sys.argv[2]
px=os.environ.get("HTTPS_PROXY")
s3=fs.S3FileSystem(anonymous=True,region="us-west-2",proxy_options=px,tls_ca_file_path=os.path.expanduser("~/.ccr/ca-bundle.crt")) if 'tls_ca_file_path' in (fs.S3FileSystem.__init__.__doc__ or '') else fs.S3FileSystem(anonymous=True,region="us-west-2",proxy_options=px)
d=ds.dataset(f"overturemaps-us-west-2/release/2026-12-16.0/theme={th}/type={t}/",filesystem=s3,format="parquet")
b=lambda k:pc.field("bbox",k)
f=(b("xmin")<-111.8664)&(b("xmax")>-111.8822)&(b("ymin")<40.7535)&(b("ymax")>40.7380)
cols=[c for c in d.schema.names if c in("id","geometry","subtype","class","names","categories","source_tags","height","num_floors","surface","road_surface","subclass","sources","width","roof_shape","number","street","categories","basic_category")]
tb=d.to_table(filter=f,columns=cols).to_pylist()
out=[]
for r in tb:
    g=shapely.from_wkb(r.pop("geometry")); out.append({"type":"Feature","geometry":shapely.geometry.mapping(g),"properties":r})
json.dump({"type":"FeatureCollection","features":out},open(f"/home/user/dl/ov3/{t}.geojson","w"),default=str)
print(t,len(out),d.schema.names)
