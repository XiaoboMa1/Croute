SUBDIRS = croute_reactor croute_dns croute_reporter croute_lb_agent api/cpp/croute_api api/cpp/example

.PHONY: all

all:
	@list='$(SUBDIRS)'; for subdir in $$list; do \
		echo "build in $$subdir";\
		$(MAKE) -C $$subdir; \
	done

.PHONY: clean

clean:
	@list='$(SUBDIRS)'; for subdir in $$list; do \
		echo "clien in $$subdir";\
		$(MAKE) -C $$subdir clean; \
	done
	
