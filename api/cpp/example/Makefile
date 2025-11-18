CXX = g++
CFLAGS = -g -O2 -Wall   -Wno-deprecated



croute_REACTOR=../../../croute_reactor
croute_REACTOR_H =$(croute_REACTOR)/include
croute_REACTOR_LIB=$(croute_REACTOR)/lib  -lreactor

all:
		$(CXX) $(CFLAGS) -o example example.cpp  -I ../croute_api -I$(croute_REACTOR_H) ../lib/libcrouteclient.a  -lprotobuf
		$(CXX) $(CFLAGS) -o simulator simulator.cpp  -I ../croute_api -I$(croute_REACTOR_H) ../lib/libcrouteclient.a  -lprotobuf
		$(CXX) $(CFLAGS) -o get_route get_route.cpp  -I ../croute_api -I$(croute_REACTOR_H) ../lib/libcrouteclient.a  -lprotobuf
		$(CXX) $(CFLAGS) -o get_host get_host.cpp  -I ../croute_api -I$(croute_REACTOR_H) ../lib/libcrouteclient.a  -lprotobuf
		$(CXX) $(CFLAGS) -o qps qps.cpp  -I ../croute_api -I$(croute_REACTOR_H) ../lib/libcrouteclient.a  -lprotobuf -lpthread

.PHONY: clean

clean:
		-rm ./example ./simulator ./get_route ./get_host ./qps

