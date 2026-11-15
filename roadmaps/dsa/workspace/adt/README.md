# adt/

ADT contracts: one header per abstract data type (`queue.h`, `map.h`, `pq.h`) with CMDQ prototypes and documented behavior but no struct, plus one shared test suite per contract (`test_queue.c`). Every schema that implements a contract must pass its suite unchanged.
