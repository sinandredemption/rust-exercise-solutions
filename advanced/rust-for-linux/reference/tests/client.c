#define _GNU_SOURCE
#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ioctl.h>
#include <sys/mman.h>
#include <sys/uio.h>
#include <unistd.h>
#define NODE "/dev/rfl-lab"
#define CHECK(x) do { if (!(x)) { fprintf(stderr, "FAIL line %d: %s (errno=%d)\n", __LINE__, #x, errno); exit(1); } } while (0)
static void rw(int fd)
{
    unsigned char out[300], payload[300];
    const unsigned char msg[] = {0x41, 0, 0xff, 0x42};
    CHECK(read(fd,out,1)==0 && write(fd,msg,4)==4 && write(fd,msg,0)==0);
    int other=open(NODE,O_RDWR|O_CLOEXEC), alias=dup(fd);
    CHECK(other>=0 && alias>=0 && read(other,out,1)==0);
    CHECK(read(fd,out,0)==0);
    CHECK(read(fd,out,2)==2 && memcmp(out,msg,2)==0);
    CHECK(read(alias,out,sizeof(out))==2 && memcmp(out,msg+2,2)==0);
    CHECK(read(fd,out,1)==0 && close(other)==0 && close(alias)==0);
    puts("PASS: binary bytes, zero count, short read, EOF, independent open, shared dup offset");
    for (size_t i=0;i<sizeof(payload);i++) payload[i]=(unsigned char)i;
    CHECK(write(fd,payload,sizeof(payload))==256);
    CHECK(read(fd,out,sizeof(out))==256 && memcmp(out,payload,256)==0);
    CHECK(read(fd,out,1)==0);
    puts("PASS: oversized write=256, read=256, next read=0");
    char aa[]="ab", bb[]="cd";
    CHECK(writev(fd,(struct iovec[]){{aa,2},{bb,2}},2)==4);
    CHECK(readv(fd,(struct iovec[]){{out,1},{out+1,3}},2)==4);
    CHECK(memcmp(out,"abcd",4)==0 && read(fd,out,1)==0);
    puts("PASS: valid writev/readv, then EOF");
    long page=sysconf(_SC_PAGESIZE);
    CHECK(page>0);
    void *bad=mmap(NULL,(size_t)page,PROT_NONE,MAP_PRIVATE|MAP_ANONYMOUS,-1,0);
    CHECK(bad!=MAP_FAILED && write(fd,"keep",4)==4);
    CHECK(read(fd,out,1)==1 && out[0]=='k');
    errno=0;
    CHECK(writev(fd,(struct iovec[]){{bad,1}},1)==-1 && errno==EFAULT);
    errno=0;
    CHECK(readv(fd,(struct iovec[]){{bad,1}},1)==-1 && errno==EFAULT);
    CHECK(read(fd,out,sizeof(out))==3 && memcmp(out,"eep",3)==0);
    CHECK(read(fd,bad,1)==0); /* EOF must not touch an unused bad destination. */
    puts("PASS: zero-progress faults give EFAULT, preserving bytes and offset");
    char xy[]="XY";
    CHECK(writev(fd,(struct iovec[]){{xy,2},{bad,1}},2)==2);
    CHECK(read(fd,out,sizeof(out))==2 && memcmp(out,"XY",2)==0);
    CHECK(read(fd,out,1)==0 && write(fd,"XYZ",3)==3);
    CHECK(readv(fd,(struct iovec[]){{out,1},{bad,1}},2)==1 && out[0]=='X');
    CHECK(read(fd,out,sizeof(out))==2 && memcmp(out,"YZ",2)==0);
    CHECK(read(fd,out,1)==0 && munmap(bad,(size_t)page)==0);
    CHECK(write(fd,"discard",7)==7);
    puts("PASS: partial fault writes 2 bytes or reads 1 byte, without stale tail");
}
int main(int argc,char **argv)
{
    CHECK(argc==2);
    int fd=open(NODE,O_RDWR|O_CLOEXEC);
    if (!strcmp(argv[1],"reject-open")) {
        CHECK(fd==-1 && errno==ENOTTY); puts("PASS: open -> ENOTTY"); return 0;
    }
    CHECK(fd>=0);
    if (!strcmp(argv[1],"open")) {
        CHECK(close(fd)==0); puts("PASS: open/close"); return 0;
    }
    CHECK(!strcmp(argv[1],"central") || !strcmp(argv[1],"advanced"));
    CHECK(ioctl(fd,_IO('|',0x80),0UL)==0);
    errno=0;
    CHECK(ioctl(fd,_IO('|',0),0UL)==-1 && errno==ENOTTY);
    puts("PASS: HELLO -> 0; unknown ioctl -> ENOTTY");
    int advanced=!strcmp(argv[1],"advanced");
    if (advanced) rw(fd);
    CHECK(close(fd)==0);
    if (advanced) {
        char byte;
        fd=open(NODE,O_RDWR|O_CLOEXEC);
        CHECK(fd>=0 && read(fd,&byte,1)==0 && close(fd)==0);
        puts("PASS: reopen after close is empty");
    }
    return 0;
}
