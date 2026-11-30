FROM docker.io/searxng/searxng:latest

USER root
RUN apk add --no-cache tor unzip

# the project zip sits next to this Dockerfile
COPY fireleg-tarantula-server.zip /tmp/f.zip
RUN unzip -q /tmp/f.zip -d /tmp/f \
 && P=/tmp/f/fireleg-tarantula \
 && mkdir -p /usr/local/searxng/fireleg /etc/searxng /etc/tor \
 && cp -r $P/fireleg/. /usr/local/searxng/fireleg/ \
 && sed 's#socks5h://tor:9050#socks5h://127.0.0.1:9050#g' $P/config/settings.yml > /etc/searxng/settings.yml \
 && IMG=/usr/local/searxng/searx/static/themes/simple/img \
 && cp $P/icons/192.png $P/icons/512.png $P/icons/favicon.png $IMG/ \
 && cp $P/space/torrc /etc/tor/torrc \
 && cp $P/space/start.sh /start.sh \
 && sed -i 's/\r$//' /start.sh \
 && chmod +x /start.sh \
 && rm -rf /tmp/f /tmp/f.zip

ENV PYTHONPATH=/usr/local/searxng \
    FORCE_OWNERSHIP=false \
    FIRELEG_SOFT_TIMEOUT=1.5 \
    FIRELEG_MIN_RESULTS=10 \
    FIRELEG_FALLBACK_ENGINES="duckduckgo,brave tor" \
    FIRELEG_CACHE_TTL=300 \
    FIRELEG_NEWS_TTL=900

EXPOSE 8080
ENTRYPOINT ["/start.sh"]
