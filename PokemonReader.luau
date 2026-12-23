-- ModuleScript. Pass the binary response body of a trusted PKM1 file.
local names={"Mesh","Normal","Shiny","Idle","Walk","Run","Attack","Cry","Faint","Hit","SourceIdle","SourceWalk","SourceRun"}
return function(body)
 local data=buffer.fromstring(body)
 assert(#body>=60 and buffer.readstring(data,0,4)=="PKM1","Invalid PKM1 header")
 local flags=buffer.readu32(data,4)
 local offset=60
 local blocks={}
 local result={fallback={},distinctShiny=bit32.band(flags,128)==0}
 for i,key in ipairs(names) do
  local size=buffer.readu32(data,4+4*i)
  assert((i>10 or size>0) and offset+size<=#body,"Invalid block "..key)
  if size>0 then blocks[key]={offset,size} end
  if i>=4 and i<=10 then result.fallback[key]=bit32.btest(flags,2^(i-4)) end
  offset+=size
 end
 assert(offset==#body,"Unexpected trailing bytes")
 function result.compressed(key)
  local block=assert(blocks[key],"Missing block "..key)
  local dst=buffer.create(block[2])
  buffer.copy(dst,0,data,block[1],block[2])
  return dst
 end
 function result.read(key)
  return game:GetService("EncodingService"):DecompressBuffer(result.compressed(key),Enum.CompressionAlgorithm.Zstd)
 end
 return result
end
