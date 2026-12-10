grep -q "export const roomLabel" lib/data.js || cat >> lib/data.js <<'EOF'

// ترقيم العرض: المجموعة الثانية تظهر من 1 إلى 10 (داخلياً تبقى 11–20)
export const roomNo = (id) => (id <= 10 ? id : id - 10);
export const roomLabel = (id) => (id <= 10 ? String(id) : `${id - 10} (م2)`);
EOF
python3 - <<'PY'
def patch(path, pairs):
    try:
        s = open(path, encoding="utf-8").read()
    except FileNotFoundError:
        print("missing", path); return
    for old, new in pairs:
        if new in s and old not in s:
            continue
        if old not in s:
            print("WARN not found in", path, ":", old[:50]); continue
        s = s.replace(old, new)
    open(path, "w", encoding="utf-8").write(s)
    print("ok", path)

patch("app/(app)/rooms/page.js", [
    ("import { monthReport, today, dateFor, dYM, ym } from '@/lib/data';", "import { monthReport, today, dateFor, dYM, ym, roomNo, roomLabel } from '@/lib/data';"),
    ("<b>غرفة {r.id}</b>", "<b>غرفة {roomNo(r.id)}</b>"),
    ("title={`غرفة ${room.id} –", "title={`غرفة ${roomLabel(room.id)} –"),
    ("'المجموعة الثانية – غرف 11 إلى 20'", "'المجموعة الثانية – غرف 1 إلى 10'"),
])
patch("app/(app)/rooms/[id]/page.js", [
    ("import { electricityMap, tenantStatement, nowYM } from '@/lib/data';", "import { electricityMap, tenantStatement, nowYM, roomLabel } from '@/lib/data';"),
    ("<h1>كشف حساب – غرفة {roomId}</h1>", "<h1>كشف حساب – غرفة {roomLabel(roomId)}</h1>"),
    ("<h1>غرفة {roomId}</h1>", "<h1>غرفة {roomLabel(roomId)}</h1>"),
])
patch("app/(app)/reports/page.js", [
    ("import { monthReport } from '@/lib/data';", "import { monthReport, roomLabel, roomNo } from '@/lib/data';"),
    ("<tr key={r.tenant_id}><td>{r.room_id}</td>", "<tr key={r.tenant_id}><td>{roomLabel(r.room_id)}</td>"),
    ("<td>{x.date}</td><td>{x.room_id}</td>", "<td>{x.date}</td><td>{roomLabel(x.room_id)}</td>"),
    ("[r.room_id, r.tenant,", "[roomLabel(r.room_id), r.tenant,"),
    ("[x.date, x.room_id,", "[x.date, roomLabel(x.room_id),"),
    ("(/^\\d+$/.test(qq) ? r.room_id === +qq :", "(/^\\d+$/.test(qq) ? roomNo(r.room_id) === +qq :"),
])
patch("app/(app)/maintenance/page.js", [
    ("import { today, dYM, ym, landlordMaintenance } from '@/lib/data';", "import { today, dYM, ym, landlordMaintenance, roomLabel } from '@/lib/data';"),
    ("value={r.id}>غرفة {r.id}</option>", "value={r.id}>غرفة {roomLabel(r.id)}</option>"),
    ("<tr key={x.id}><td>{x.room_id}</td><td>{x.date}</td>", "<tr key={x.id}><td>{roomLabel(x.room_id)}</td><td>{x.date}</td>"),
    ("<tr key={x.id}><td>{t?.room_id}</td>", "<tr key={x.id}><td>{t ? roomLabel(t.room_id) : ''}</td>"),
])
PY
rm -f update6.sh
git add -A && git commit -m "group 2 numbered 1-10" && git push
