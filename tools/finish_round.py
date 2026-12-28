"""Run one three-view Flash trial per configuration. Resume without --submit."""
import argparse
import base64
import json
import struct
import time
from urllib.request import urlopen

import hy3d_sedan as api
from street_views import D


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--submit', action='store_true')
    args = parser.parse_args()
    variant = 'bin'
    pbr = True
    stem = f"bin.{api.MODEL}.main-top"
    state = D / (stem + '.id')
    dest = D / (variant + '.glb')
    if dest.exists():
        return
    key = api.credential()
    if not state.exists():
        if not args.submit:
            parser.error('No job to resume. Use --submit for one job.')

        def photo(view):
            return base64.b64encode((D / f'{variant}.{view}.png').read_bytes()).decode()

        payload = dict(image_base64=photo("front"), multi_view_images=[
            dict(view_type=v, view_image_base64=photo(v)) for v in ('right', 'top')
        ], enable_pbr=pbr, face_count=15000)
        state.touch(exist_ok=False)
        reply = api.request('submit', key, payload)
        if not reply.get('id'):
            raise SystemExit(reply.get('error') or 'Unknown submission state')
        state.write_text(str(reply['id']))
    job = state.read_text().strip()
    if not job:
        raise SystemExit('Uncertain submission. Check the provider before retrying.')
    for _ in range(120):
        result = api.request('query', key, dict(id=job))
        receipt = {k: result.get(k) for k in ('request_id','status','error','result_credit_consumed')}
        receipt.update(views=["front","right","top"],model=api.MODEL, id=job, enable_pbr=pbr, face_count=15000)
        state.with_suffix('.json').write_text(json.dumps(receipt, ensure_ascii=False, indent=2))
        if result['status'] not in ('queued', 'in_progress'):
            break
        time.sleep(5)
    print(receipt, flush=True)
    if result['status'] != 'completed':
        raise SystemExit(1)
    (D / (variant+'.credits')).write_text(str(result.get('result_credit_consumed')))
    link = next(m['url'] for m in result['data'] if m['type'].lower() == 'glb')
    assert link.startswith('https://')
    raw = urlopen(link, timeout=120).read()
    assert raw[:4] == b'glTF' and len(raw) == struct.unpack_from('<I', raw, 8)[0]
    doc = json.loads(raw[20:20+struct.unpack_from('<I', raw, 12)[0]])
    print(doc['materials'], doc['meshes'][:1], len(doc['images']))
    assert len(doc['meshes']) == len(doc['meshes'][0]['primitives']) == 1
    assert doc['images'] and doc['materials']
    dest.write_bytes(raw)


if __name__ == '__main__':
    main()
