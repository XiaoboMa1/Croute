TARGET= ../lib/libcrouteclient.a
CXX=g++
CFLAGS=-g -O2 -Wall -Wno-deprecated

BASE=../../../base
BASE_H=$(BASE)/include

PROTO = $(BASE)/proto
PROTO_H = $(BASE)/proto

croute_REACTOR=../../../croute_reactor
croute_REACTOR_H =$(croute_REACTOR)/include
croute_REACTOR_LIB=$(croute_REACTOR)/lib  -lreactor

OTHER_LIB = -lpthread -ldl -lprotobuf
SRC= ./
INC= -I./ -I$(BASE_H) -I$(croute_REACTOR_H) -I$(PROTO_H)

LIB= -L$(croute_REACTOR_LIB) $(OTHER_LIB) 


OBJS = $(addsuffix .o, $(basename $(wildcard $(SRC)/*.cpp)))
OBJS += $(PROTO)/croute.pb.o

$(TARGET): $(OBJS)
	mkdir -p ../lib
	ar cqs $@ $^

%.o: %.cpp
	$(CXX) $(CFLAGS) -c -o $@ $< $(INC) 

.PHONY: clean

clean:
	-rm -f ./*.o $(TARGET) $(PROTO)/*.o
