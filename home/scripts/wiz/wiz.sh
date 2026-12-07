BULB=${BULB:-192.168.1.17}

send() {
	for _ in 1 2; do
		echo -n "$1" > /dev/udp/"$BULB"/38899
	done
}

status() {
	local reply
	reply=$(echo -n '{"method":"getPilot","params":{}}' | socat -T1 - "UDP:$BULB:38899" 2>/dev/null)
	case $reply in
		*'"state":true'*)  echo on ;;
		*'"state":false'*) echo off ;;
		*)                 echo offline ;;
	esac
}

case $1 in
	status) status ;;
	theme)
		f=$HOME/.cache/matugen-bulb
		if [ -s "$f" ]; then
			exec "$0" hex "$(cat "$f")" "${2:-60}"
		else
			send '{"method":"setPilot","params":{"state":true}}'
		fi
		;;
	hex)
		h=${2#\#}
		if [ ${#h} -ne 6 ]; then
			echo "usage: wiz hex #rrggbb [dimming]" >&2
			echo "wiz status: on | off | offline" >&2
			echo "wiz theme: activate it" >&2
			exit 1
		fi
		send "{\"method\":\"setPilot\",\"params\":{\"state\":true,\"r\":$((16#${h:0:2})),\"g\":$((16#${h:2:2})),\"b\":$((16#${h:4:2})),\"dimming\":${3:-60}}}"
		;;
	sync)
		[ "$(status)" = on ] || exit 0
		f=$HOME/.cache/matugen-bulb
		[ -s "$f" ] && exec "$0" hex "$(cat "$f")" "${2:-60}"
		;;
	temp) send "{\"method\":\"setPilot\",\"params\":{\"state\":true,\"temp\":$2,\"dimming\":${3:-50}}}" ;;
	on)   send '{"method":"setPilot","params":{"state":true}}' ;;
	off)  send '{"method":"setPilot","params":{"state":false}}' ;;
	*)    echo "usage: wiz {hex #rrggbb [dim] | temp K [dim] | on | off}" >&2; exit 1 ;;
esac
