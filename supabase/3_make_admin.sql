-- يجعل حساباً مسجّلاً مديراً للمنصة.
-- 1) سجّل حساباً عادياً من التطبيق.  2) ضع بريده هنا ثم Run.
update public.profiles
set role = 'admin'
where id = (select id from auth.users where lower(email) = lower('ضع-البريد-هنا'))
returning id, role, full_name;
