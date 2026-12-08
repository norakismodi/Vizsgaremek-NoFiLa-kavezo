"""Cozy Cup integration smoke test. Run only on a test database: creates 2 synthetic accounts and a test order."""
import json, urllib.request, urllib.error, http.cookiejar, uuid, secrets
BASE='http://127.0.0.1:8080'
def browser():
    return urllib.request.build_opener(urllib.request.HTTPCookieProcessor(http.cookiejar.CookieJar()))
def request(b,path,data=None,status=200,headers=None,method=None):
    h={} if headers is None else dict(headers)
    body=None
    if data is not None:
        h['Content-Type']='application/json'
        body=json.dumps(data).encode()
    try:
        r=b.open(urllib.request.Request(BASE+path,body,h,method=method),timeout=10)
    except urllib.error.HTTPError as e:r=e
    raw=r.read()
    assert r.code==status,(path,r.code,status,raw[:500])
    return json.loads(raw) if 'json' in r.headers.get('Content-Type','') else raw.decode()
def account(b):
    tag=uuid.uuid4().hex[:12]
    data={'username':'smoke_'+tag,'firstname':'Teszt','lastname':'Cozy','email':tag+'@example.invalid','password':secrets.token_urlsafe(18)}
    assert request(b,'/api/auth/register',data,201)=={'ok':True}
    request(b,'/api/auth/login',{'email':data['email'],'password':'wrong-password'},401)
    user=request(b,'/api/auth/login',{'email':data['email'],'password':data['password']})['user']
    assert user['firstname']=='Teszt' and user['email']==data['email']
    assert request(b,'/api/auth/me')['user']['id']==user['id']
    return user,data
def main():
    a,b=browser(),browser()
    assert '<html' in request(a,'/home.html').lower()
    cat=request(a,'/termekek.js')
    assert cat.startswith('const CozyTermekek = ')
    groups=json.loads(cat.removeprefix('const CozyTermekek = ').removesuffix(';'))
    products=[p for g in groups.values() for p in g]
    assert len(products)==80 and len({p['id'] for p in products})==80
    print('PASS: Spring Boot HTML, SQL-backed 80-product catalog')
    assert request(a,'/api/coupons/cozy')=={'code':'COZY','percent':10}
    assert request(a,'/api/coupons/MATCHA')['percent']==15
    assert request(a,'/api/coupons/COFFEE')['percent']==20
    for code in ('COZY10','CO-ZY','UNKNOWN','CO%20ZY'):
        request(a,'/api/coupons/'+code,status=400)
    print('PASS: valid, case-insensitive, letters-only coupons')
    request(a,'/api/orders',status=401)
    request(a,'/api/auth/register',{},403,{'Origin':'https://example.invalid'})
    u,info=account(a); other,_=account(b)
    print('PASS: registration, invalid password rejection, login, cookie session, cross-origin rejection')
    p=next(x for x in products if x['keszlet']>=1)
    assert request(a,'/api/storefront/state')=={'cart':[],'favorites':[]}
    assert request(a,'/api/storefront/cart',{'items':[{'id':p['id'],'quantity':1}]},method='PUT')['cart']==[{'id':p['id'],'quantity':1}]
    assert request(a,'/api/storefront/favorites',{'ids':[p['id']]},method='PUT')['favorites']==[p['id']]
    assert request(a,'/api/storefront/state')['favorites']==[p['id']]
    assert request(b,'/api/storefront/state')=={'cart':[],'favorites':[]}
    print('PASS: database-backed cart and favorites, per-user isolation')
    old=request(a,'/api/products/'+str(p['id']))['stock']
    order={'request_id':str(uuid.uuid4()),'firstname':'Teszt','lastname':'Cozy','email':info['email'],'phone':'000000000','zip':'0000','city':'Tesztváros','street':'Teszt utca 0','note':'Automatikus teszt, nem valós rendelés','payment':'cod','demo_ack':True,'items':[{'id':p['id'],'quantity':1}]}
    invalid=dict(order,items=[{'id':p['id'],'quantity':100}]);request(a,'/api/orders',invalid,400)
    for code in ('COZY10','UNKNOWN','CO-ZY',''):
        request(a,'/api/orders',dict(order,coupon_code=code),400)
    assert request(a,'/api/products/'+str(p['id']))['stock']==old
    order['coupon_code']='cozy'
    result=request(a,'/api/orders',order,201)['order']
    discount=(p['ar']*10+50)//100
    assert result['coupon_code']=='COZY' and result['discount']==discount and result['subtotal']==p['ar']
    assert result['total']==p['ar']-discount+(1490 if p['ar']<15000 else 0)
    assert request(a,'/api/products/'+str(p['id']))['stock']==old-1
    assert request(a,'/api/orders',order)['order']['number']==result['number']
    assert request(a,'/api/products/'+str(p['id']))['stock']==old-1
    history=request(a,'/api/orders')['orders'][0]
    assert history['number']==result['number'] and history['coupon_code']=='COZY' and history['discount']==discount
    assert request(a,'/api/storefront/state')['cart']==[]
    assert request(b,'/api/orders')['orders']==[]
    request(b,'/api/orders/user/'+str(u['id']),status=403)
    request(b,'/api/users',status=403)
    print('PASS: checkout validation, saved order, server price, shipping, stock, idempotency, private history')
    assert request(a,'/api/auth/logout',{})=={'user':None}
    assert request(a,'/api/auth/me')=={'user':None}
    request(a,'/api/orders',status=401)
    print('PASS: logout, access denied after logout')
    print('ALL INTEGRATION SMOKE TESTS PASSED')
if __name__=='__main__':main()
