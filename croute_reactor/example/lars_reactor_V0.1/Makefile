CXX=g++
CFLAGS=-g -O2 -Wall -fPIC -Wno-deprecated 

INC=-I../../include
LIB=-L../../lib -lreactor 
OBJS = $(addsuffix .o, $(basename $(wildcard *.cc)))

all:
	        $(CXX) -o hello_croute $(CFLAGS)  hello_croute.cpp $(INC) $(LIB)
	        $(CXX) -o croute_reactor_test $(CFLAGS)  croute_reactor.cpp $(INC) $(LIB)

clean:
	        -rm -f *.o hello_croute croute_reactor_test
