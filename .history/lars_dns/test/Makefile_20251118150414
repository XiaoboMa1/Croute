TARGET= croute_dns_test
CXX=g++
CFLAGS=-g -O2 -Wall -Wno-deprecated

BASE=../../base
BASE_H=$(BASE)/include

PROTO = $(BASE)/proto
PROTO_H = $(BASE)/proto

croute_REACTOR=../../croute_reactor
croute_REACTOR_H =$(croute_REACTOR)/include
croute_REACTOR_LIB=$(croute_REACTOR)/lib  -lreactor


OTHER_LIB = -lpthread -ldl -lprotobuf

INC= -I./include -I$(BASE_H) -I$(croute_REACTOR_H) -I$(PROTO_H)

LIB=  -L$(croute_REACTOR_LIB) $(OTHER_LIB) 


OBJS = croute_dns_test.o
OBJS += $(PROTO)/croute.pb.o

$(TARGET): $(OBJS)
	$(CXX) $(CFLAGS) -o $(TARGET) $(OBJS) $(INC) $(LIB)

%.o: %.cpp
	$(CXX) $(CFLAGS) -c -o $@ $< $(INC) 

.PHONY: clean

clean:
	-rm -f ./*.o $(TARGET) 
