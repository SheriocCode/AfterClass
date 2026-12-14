extends RefCounted
# Bounded local save record. The original v1 Dictionary is left intact
# inside Zstandard. The header can be read without allocating any image.
# [AC06][stored size][raw size][id hash][timestamp][32-byte checksum][data]
const CODE=0x36304341
const HEADER=56
const LIMIT=8*1024*1024
const PACK=FileAccess.COMPRESSION_ZSTD

static func digest(buffer):
	var sha=HashingContext.new()
	sha.start(HashingContext.HASH_SHA256)
	sha.update(buffer)
	return sha.finish()

static func read(path,id,short=false):
	if not FileAccess.file_exists(path):return {}
	var f=FileAccess.open(path,FileAccess.READ)
	if not f:return {}
	var size=f.get_length()
	if size<12 or size>LIMIT+HEADER:return {}
	var tag=f.get_32()
	if tag!=CODE:
		# The older format stored a single object-free Variant with a size
		# prefix. Never hand a forged length to get_var.
		if tag!=size-4 or tag<8 or tag>LIMIT:return {}
		f.seek(0)
		var older=f.get_var(false)
		if older is Dictionary and older.get("id")==id:return older
		return {}
	if size<=HEADER:return {}
	var count=f.get_32()
	var raw=f.get_32()
	if count!=size-HEADER or count<=0 or raw<=0 or raw>LIMIT:return {}
	if f.get_32()!=String(id).hash():return {}
	var stamp=f.get_double()
	if not is_finite(stamp) or stamp<.0:return {}
	var checksum=f.get_buffer(32)
	if short:return {"time":stamp,"id":id}
	var packed=f.get_buffer(count)
	if packed.size()!=count or checksum!=digest(packed):return {}
	var bytes=packed.decompress(raw,PACK)
	if bytes.size()!=raw:return {}
	var data=bytes_to_var(bytes)
	if not data is Dictionary or data.get("id")!=id or data.get("time")!=stamp:return {}
	return data

static func write(path,data,rotate):
	var packet=var_to_bytes(data)
	if packet.size()>LIMIT or packet.is_empty():return false
	var packed=packet.compress(PACK)
	if packed.is_empty() or packed.size()>LIMIT:return false
	var next=path+".part"
	var f=FileAccess.open(next,FileAccess.WRITE)
	if not f:return false
	f.store_32(CODE)
	f.store_32(packed.size())
	f.store_32(packet.size())
	f.store_32(String(data.id).hash())
	f.store_double(data.time)
	f.store_buffer(digest(packed))
	f.store_buffer(packed)
	f.flush()
	var valid=f.get_error()==OK and f.get_length()==HEADER+packed.size()
	f.close()
	if not valid:return false
	# Never rotate a truncated record on top of a working backup. If the
	# second rename fails, both candidates are still readable on restart.
	if rotate:
		if DirAccess.rename_absolute(path,path+".bak")!=OK:return false
	return DirAccess.rename_absolute(next,path)==OK
