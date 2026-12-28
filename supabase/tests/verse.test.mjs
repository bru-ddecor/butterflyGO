// node --test supabase/tests/verse.test.mjs (Node 24). Sem acesso à rede.
import test from 'node:test';
import assert from 'node:assert/strict';

let handler;
globalThis.Deno = {
  serve: fn => { handler = fn; },
  env: { get: key => key === 'SUPABASE_URL' ? 'https://example.invalid' : 'mock' },
};
await import('../functions/verse/index.ts');

const call = () => handler(new Request('https://example.invalid', {
  method: 'POST', headers: {Authorization:'Bearer mock'},
  body: JSON.stringify({last:'GEN.1.1'}),
}));

test('Sessão inválida impede consulta à YouVersion',async()=>{
  globalThis.fetch = async url => {
    assert.equal(url,'https://example.invalid/auth/v1/user');
    return new Response(null,{status:401});
  };
  assert.equal((await call()).status,401);
});

test('Apenas NVI 129, sem alterar texto, repetir referência ou retornar chave',async()=>{
  const content='  Exemplo de teste.\nSegunda linha. ';
  globalThis.fetch = async (url,options) => {
    if(url.endsWith('/user'))return Response.json({id:'user'});
    assert.equal(options.headers['x-yvp-app-key'],'mock');
    assert.equal(options.cache,'no-store');
    if(url.endsWith('/129'))return Response.json({id:129,language_tag:'pt-BR',localized_abbreviation:'NVI',copyright:'Aviso'});
    const {pathname}=new URL(url);
    assert.match(pathname,/^\/v1\/bibles\/129\/passages\//);
    return Response.json({id:pathname.split('/').pop(),content,reference:'Referência'});
  };
  const response=await call();
  assert.equal(response.status,200);
  assert.match(response.headers.get('Cache-Control'),/no-store/);
  const data=await response.json();
  assert.equal(data.text,content);
  assert.equal(data.copyright,'Aviso');
  assert.notEqual(data.id,'GEN.1.1');
  assert.ok(!JSON.stringify(data).includes('mock'));
});
