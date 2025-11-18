CXX=g++
CFLAGS=-g -O2 -Wall -fPIC -Wno-deprecated 

INC=-I../../include
LIB=-L../../lib -lreactor -lpthread
OBJS = $(addsuffix .o, $(basename $(wildcard *.cc)))

all:
	        $(CXX) -o croute_reactor_test $(CFLAGS)  croute_reactor.cpp $(INC) $(LIB)

clean:
	        -rm -f *.o hello_croute croute_reactor_test
