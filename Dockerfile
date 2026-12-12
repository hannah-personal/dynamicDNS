FROM alpine:3
RUN apk add --no-cache curl jq
COPY ddns.sh /ddns.sh
RUN chmod +x /ddns.sh
USER nobody
CMD ["/ddns.sh"]