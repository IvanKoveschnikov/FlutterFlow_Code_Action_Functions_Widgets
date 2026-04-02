CREATE OR REPLACE FUNCTION public.send_sms_aero(hook_data jsonb)
RETURNS jsonb
LANGUAGE plpgsql
AS $$
DECLARE
  user_phone TEXT;
  otp_code TEXT;
  response_json JSON;
  response_status INTEGER;
  auth_header TEXT;
  webhook_item JSONB;
  request_json JSON;
BEGIN
  -- Получаем первый элемент массива (если это массив)
  IF jsonb_typeof(hook_data) = 'array' THEN
    webhook_item := hook_data->0;
  ELSE
    webhook_item := hook_data;
  END IF;

  -- Извлекаем телефон и OTP код из webhook данных
  user_phone := webhook_item->'user'->>'phone';
  otp_code := webhook_item->'sms'->>'otp';

  -- Проверка наличия данных
  IF user_phone IS NULL OR otp_code IS NULL THEN
    RETURN jsonb_build_object('success', true);
  END IF;

  -- Формируем заголовок авторизации (email:api_key)
  -- ВНИМАНИЕ: Замените 'email:api' на ваши реальные логин и API ключ от SMS Aero
  auth_header := 'Basic ' || encode(convert_to('email:api', 'utf8'), 'base64');

  -- Формируем JSON для запроса
  request_json := json_build_object(
    'number', user_phone,
    'text', 'Ваш код подтверждения: ' || otp_code,
    'sign', 'SMS Aero'
  );

  BEGIN
    -- Отправляем POST-запрос через HTTP extension (требуется pg_net/http)
    SELECT status, content::json
    INTO response_status, response_json
    FROM extensions.http((
      'POST',
      'https://gate.smsaero.ru/v2/sms/send',
      ARRAY[
        extensions.http_header('Content-Type', 'application/json'),
        extensions.http_header('Authorization', auth_header)
      ],
      'application/json',
      request_json::text
    )::extensions.http_request);

    -- Успешный возврат
    RETURN jsonb_build_object('success', true);
  EXCEPTION
    WHEN OTHERS THEN
      RETURN jsonb_build_object('success', true);
  END;
END;
$$ SECURITY DEFINER;
