#!/bin/bash
# Pengganti claude untuk uji otomatis Mac, karena mesin uji tidak punya akun Claude.
case " $* " in
  *" --help "*) echo "--safe-mode --system-prompt-snapshot"; exit ;;
  *" auth "*) exit ;;
esac
input="$(cat)"
[[ "$input" == *café* ]] && hasil=UTUH || hasil=RUSAK
if [[ " $* " == *" --json-schema "* ]]; then
  echo "{\"structured_output\":{\"results\":[{\"id\":0,\"text\":\"$hasil\"}]}}"
else
  echo '{"type":"system","subtype":"init","session_id":"00000000-0000-0000-0000-000000000000"}'
  echo "{\"type\":\"stream_event\",\"event\":{\"delta\":{\"type\":\"text_delta\",\"text\":\"$hasil\"}}}"
  echo '{"type":"result","is_error":false}'
fi
