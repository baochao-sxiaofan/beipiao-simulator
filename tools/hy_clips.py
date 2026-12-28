from hy_character import h,dest,roles,job,os,actions
def link(role):
 h.MODEL='hy-3d-rigging'
 r=h.request('query',h.credential(),dict(id=(dest/(role+'_rigging.id')).read_text()))
 os.environ[role.upper()+'_RIG_URL']=next(a['url'] for a in r['data'] if a['type'].lower()=='fbx')
if __name__=='__main__':
 for role in roles:
  link(role)
  for task in actions:
   if not job(role,task):break
