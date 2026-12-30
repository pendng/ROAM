local DSS=game:GetService("DataStoreService")
local Run=game:GetService("RunService")
local RS=game:GetService("ReplicatedStorage")
local studio=Run:IsStudio()
local index=not studio and DSS:GetDataStore("RoamPostIndexV1") or nil
local posts=not studio and DSS:GetDataStore("RoamPostsV1") or nil
local heads,cache,throttle={},{},{}
local pageSize=3
local Archive={}
local function key(p) return "User_"..p.UserId end
local function readHead(p)
 if heads[p.UserId]~=nil then return heads[p.UserId] end
 if studio then heads[p.UserId]=0; return 0 end
 local ok,n=pcall(function() return index:GetAsync(key(p)) end)
 if not ok then return nil end
 heads[p.UserId]=tonumber(n) or 0; return heads[p.UserId]
end
-- Profiles have one writer. Reserve in the draft, then commit the record before
-- advertising the sequence. A retry uses the exact same user, sequence and token.
function Archive.Prepare(p,item)
 local head=readHead(p)
 if head==nil then return false end
 item.PublishId=item.PublishId or game:GetService("HttpService"):GenerateGUID(false)
 item.Sequence=item.Sequence or (head+1)
 return true
end
function Archive.Append(p,record,item)
 local seq=item.Sequence
 if not seq or not item.PublishId then return nil end
 record.Sequence=seq;record.Time=os.time();record.PublishId=item.PublishId
 local uid=p.UserId
 cache[uid]=cache[uid] or {}
 if studio then
  local old=cache[uid][seq]
  if old and old.PublishId~=record.PublishId then return nil end
  record=old or record
 else
  local ok,written=pcall(function()
   return posts:UpdateAsync(key(p).."_Post_"..seq,function(old)
    if old~=nil then
     if type(old)~="table" or old.PublishId~=item.PublishId then return nil end
     return old,{uid}
    end
    return record,{uid}
   end)
  end)
  if not ok or not written then return nil end
  record=written
  local ok2,head=pcall(function()
   return index:UpdateAsync(key(p),function(n)
    n=tonumber(n) or 0
    if n<seq-1 then return nil end
    return math.max(n,seq),{uid}
   end)
  end)
  if not ok2 or not head then return nil end
  heads[uid]=head
 end
 heads[uid]=math.max(heads[uid] or 0,seq)
 cache[uid][seq]=record
 return seq
end
local deletedStore=not studio and DSS:GetDataStore("RoamPostDeletesV1") or nil
local deletedCache={}
local function readDeleted(p)
 if deletedCache[p.UserId] then return deletedCache[p.UserId] end
 if studio then deletedCache[p.UserId]={};return deletedCache[p.UserId] end
 local ok,data=pcall(function() return deletedStore:GetAsync(key(p)) end)
 if not ok then return nil end
 deletedCache[p.UserId]=type(data)=="table" and data or {}
 return deletedCache[p.UserId]
end
local function get(p,page)
 local total=readHead(p);local deleted=readDeleted(p)
 if not total or not deleted then return {Error=true,Items={},Page=1,Pages=1} end
 local visible={}
 for seq=1,total do if not deleted[tostring(seq)] then table.insert(visible,seq) end end
 local pages=math.max(1,math.ceil(#visible/pageSize))
 page=tonumber(page) or pages
 if page~=page or page==0 then page=pages end
 page=math.clamp(math.floor(page),1,pages)
 local items={};cache[p.UserId]=cache[p.UserId] or {}
 for i=(page-1)*pageSize+1,math.min(page*pageSize,#visible) do
  local seq=visible[i];local record=cache[p.UserId][seq]
  if record==nil and not studio then
   local ok,result=pcall(function() return posts:GetAsync(key(p).."_Post_"..seq) end)
   if not ok then return {Error=true,Items={},Page=page,Pages=pages} end
   record=result;if record then cache[p.UserId][seq]=record end
  end
  if record then table.insert(items,record) end
 end
 if not studio then for seq in pairs(cache[p.UserId]) do if math.abs(seq-(visible[(page-1)*pageSize+1] or 0))>9 then cache[p.UserId][seq]=nil end end end
 return {Items=items,Page=page,Pages=pages,Total=#visible}
end
local remotes=RS:WaitForChild("RoamRemotes")
local fn=remotes:FindFirstChild("GetPosts") or Instance.new("RemoteFunction")
fn.Name="GetPosts"; fn.Parent=remotes
fn.OnServerInvoke=function(p,page,ownerId)
 local target=p
 if ownerId~=nil and ownerId~=p.UserId then
  if type(ownerId)~="number" then return {Error=true} end
  target=game:GetService("Players"):GetPlayerByUserId(ownerId)
  if not target then return {Error=true} end
 end
 local now=os.clock()
 if now-(throttle[p] or -10)<.5 then return {Error=true,Items={},Page=1,Pages=1} end
 throttle[p]=now
 if type(page)~="number" or page~=page then return {Error=true} end
 local result=get(target,page)
 for i,record in ipairs(result.Items or {}) do
  local copy=table.clone(record);copy.PublishId=nil;copy.OwnerId=target.UserId;copy.OwnerName=target.Name;result.Items[i]=copy
 end
 return result
end
local del=remotes:FindFirstChild("DeletePost") or Instance.new("RemoteFunction")
del.Name="DeletePost";del.Parent=remotes
local deleteThrottle={}
del.OnServerInvoke=function(p,seq)
 if type(seq)~="number" or seq~=seq or seq~=math.floor(seq) or seq<1 then return false end
 local now=os.clock();if now-(deleteThrottle[p] or -10)<1 then return false end;deleteThrottle[p]=now
 local total=readHead(p);local deleted=readDeleted(p)
 if not total or not deleted or seq>total or deleted[tostring(seq)] then return false end
 if not studio then
  local ok,result=pcall(function()
   return deletedStore:UpdateAsync(key(p),function(old)
    local d=type(old)=="table" and old or {};d[tostring(seq)]=true;return d,{p.UserId}
   end)
  end)
  if not ok then return false end
  deletedCache[p.UserId]=result
  local removed,err=pcall(function() posts:RemoveAsync(key(p).."_Post_"..seq) end)
  if not removed then warn("ROAM post removal:",err) end
 else deleted[tostring(seq)]=true end
 if cache[p.UserId] then cache[p.UserId][seq]=nil end
 p:SetAttribute("FeedRevision",(p:GetAttribute("FeedRevision") or 0)+1)
 return true
end
game:GetService("Players").PlayerRemoving:Connect(function(p)
 throttle[p]=nil;deleteThrottle[p]=nil;deletedCache[p.UserId]=nil
 if not studio then heads[p.UserId]=nil; cache[p.UserId]=nil end
end)
return Archive
