-- =====================================================================
-- Perketat hak EXECUTE fungsi.
-- Masalah: default privileges Supabase memberi EXECUTE semua fungsi baru
-- ke `authenticated`, sehingga staf login bisa memanggil langsung
-- track_lookup / track_lookup_by_order (lolos rate limit, bisa enumerasi
-- kode lacak), rate_limit_hit (memblokir/mereset kuota orang lain),
-- public_settings, next_order_no & gen_track_code (menghabiskan nomor urut).
-- Perbaikan: cabut semua, lalu beri ulang hanya yang dipakai aplikasi.
-- =====================================================================

revoke execute on all functions in schema public from public, anon, authenticated;

-- Fungsi baru di masa depan tidak otomatis bisa dipanggil klien; wajib grant eksplisit.
alter default privileges in schema public revoke execute on functions from public, anon, authenticated;

-- Dipakai RLS / view / aplikasi (klien login)
grant execute on function public.my_role()                     to authenticated;
grant execute on function public.is_staff()                    to authenticated;
grant execute on function public.status_index(public.order_status) to authenticated;
grant execute on function public.stage_owner(public.order_status)  to authenticated;
grant execute on function public.status_index_to_status(integer)   to authenticated;
grant execute on function public.next_design_slot(uuid, smallint)  to authenticated;
grant execute on function public.change_order_status(uuid, public.order_status, text, text, text) to authenticated;
grant execute on function public.set_order_issue(uuid, text)   to authenticated;
grant execute on function public.set_order_resi(uuid, text, text) to authenticated;
grant execute on function public.log_audit(text, uuid, jsonb)  to authenticated;
grant execute on function public.get_order_customer(uuid)      to authenticated;
grant execute on function public.dashboard_summary()           to authenticated;
grant execute on function public.tv_board()                    to authenticated;
grant execute on function public.analytics(integer)            to authenticated;
grant execute on function public.repeat_customers(integer)     to authenticated;
grant execute on function public.reorder_order(uuid, date, integer) to authenticated;

-- Halaman publik /lacak & rate limit hanya lewat server (service_role)
grant execute on all functions in schema public to service_role;
