{
  inputs,
  self,
  ...
}: {
  flake = {
    commonModules.secrets = {pkgs, ...}: {
      security.nix-secrets = {
        enable = true;
        extraPackages = [pkgs.age-plugin-fido2-hmac];
        recipientAliases = {
          all-hosts = [
            "ACE"
            "anju"
            "annette"
            "cookie"
            "daiya"
            "escapepod3"
            "fido"
            "kaie"
            "murtle"
            "shin"
            "turtle"
            "yubikey"
          ];
          ACE = "age1qa58lk685uwd9s8g3evvh9kyaf48rj0pggnsx6gc8nza4redx52qgrqyc0";
          anju = "age1scqplwn4rklvhpeve0stardu4pj34xzdzj23kq8aa9yr0xxrfysq5qenw8";
          annette = "age1qalcuch3v4039ltecqqll7qcplqq38xcc2s5czu77zqxe3p4wsvscs2exe";
          cookie = "age17tdwsudlll0ykq4xlhpm758nlawnzt43kcefp6af3vkaczperahsqslydt";
          daiya = "age1nur5twlqsdmlqtjwa2809rpj4wtj9hufayuahy4a8r6ayxfk435q25ufcj";
          escapepod3 = "age1vfznp3e6xn0cr2mef2dpd2ml8egp3dx67t80ah4ggdmm5z33ncjqfu55r3";
          fido = "age1m49edxct52q3dw8cx0x44kp9lkgvqd8kdj9wuwrpfugqqegglyks9tf6nk";
          kaie = "age1xpg656d826awgldew9svunr9r4r8rdmf8fz7zgjlgmpd809q5flsavsmkd";
          murtle = "age1eqm8wgfpc8aawaxardpypg5gcdluavplfy7gn2qp9tefwauezs2sd69wvl";
          shin = "age1vx67nthmpprcv7mws3rvp6wtqe23td8rkxvexhvay0gvsqse0saqquv2fe";
          turtle = "age16wjhsc4uaf0jnucdx649v95ztjy8645smm33w7z47nlr8378r9tsmj5jnm";
          yubikey = "age10galsk69w2j2s45e00s2zla77ycrstgu9z7avhdrer2jzj3yj9xqp0np50";

          pq-anju = "age1pq16u3mn5eune7g3x928plhhcaytlzq7y6rwehy0dvxmq2rm894axkyghzcfw0xwh5cvlp9a8xt5adn74s4xf9603d4uf7nwjqjgfurwk3m2d00s32r2hp420rh535qcj5nzawlrx8wldkw5hxvewktpy3gdvnhdnxgqe9xjfu0tmwxnjqcj095z2lu9wkc63d0rt4j2cytvuhn5pykdqqm9pee4a9grhrc8aasn8hxnd79t7fsd7qc2pgvtzdu9xuq9s3n8rz48msvf8zg0yurqgypt900vamae9t9aggcxt2dy8qrwutjhyem0qpsm4c4z2qzp0pjg387fppuh3gxu9j6vsg7g4ktutx95f7q0hy4auxhj8vlwmwujdp556gh4rdpyj6mxakjnnn0dqsnlkmf7zdfa4vkyu548nwyvg8gzxzy87t6f92kwtcsw2x2mw2ca47gw3c29008j8x90stg4vzulesv36d3xpy5jc2drwwyqskll259x3vmxwur4xwl9vyksfptezt7rgc6kw0vjexpjr3kyflgjey3luqtkcj9klgptgpvv4rxsx425p99d3ttc5kzv94skyzvuwve4ugmhxs4haa8dfmfyac6efsnm6c2q22h4jldntgrtds2cg5477fxe7lyqhymq03f3zh57sgnhhpe36r4yn75y2vrgxhhsstcuk5g35r6vmz3wtxsy6jzsz9m5jme3v4e0vmzc2hvffyp4fjvhw2udfas0u07gftjfgz89ypfaesnml6ecnzeydc44jtng2d4pp620zyt42f6qq783z88q9dqaxdn3r3uv782ewm6mdmfzuaztpvgffr5pyrvpwqpawmkfp6f97pruh2y8rawrvm4sfg3zg4yn6ecmc2msed7yktgawpm4n9474zr7pzyyyec3nnrcvplgsmg44qu2ywsnet6q85zg56vlvuygzjhuud8d4zyqj7pdstkw7szdwn23nqcslsreghaqv8esgam4svywgyx0qe45v75gjfey4s93djgfu35qwt3wznpq0yy5nr0u8dvk8kcnpdagmmzv72x6dkg9zprrtwqxh6rcy4yyprve65f90uqz9qu57u5kv3zjuzvkwv9fj3sn47zzq9e9gxdjvy755nq5y4zw0ufqclrd38frslhrx4caafhl4t28hq3krcu0x2df57vs363gcy6kh94p92m5mxcm7skmdc3edg3tn6xkdwtn9lpwfvej7wygaa6dmc9gjgc228mastcp9zcanunnw555kf6jhx6jgfd6tgh0w2jfu9j5qngx54ja7jycxk2vecgrulann9kksq5resx5nu5ec7y2npcwfa343p4ujm4p64e6s3zdydnjne08jdk4lytz5svc223hx9an0mkx4yn49gk95shxv5sh8gt5rxx7jygcynuaxu29l2ge7ssegwgj439mgedlknsv2lu47zp4226sg0z8w4f2pgexzqvns2jy9q88q6n6637fd392jl6nea7se6y7j9zt230sud6vwjnfhkukfahpsq7a5kvt0cn64snxvul5efgw8r3uuree8jv5twqwp2tp9jxkf4ku2rd3q6manhstg3eced2lfa9qg4a359pwf7qcy55kpxhrwd0vytmlw5hsy6y2rgn9zaz02axs2d7rgktk79nxsz54ywl2fpmxz4yqg9hjuwmvy8g2zsd2kgut5d7ccpthal22u8pn2n4xznzsct9vrrtm0d2332mcln4lxhqva5cs7c2pcgpxk2hghqvz45t2uvsqhjszl0ee2gmg22fj7lrexwdqk6u7jsj9w0wzsyg5rygc2mnq73er6m8hlfqxmxmjhkjvwn3rfz7gyw42rwe5au5gfaaphq3fckn82kur7lgpnv9v0u9jrjrasjn9plapr6cv5g64lep04rkrv6dcsxl";
          pq-annette = "age1pq1fte60snj00mxyqg86g8kzpzswxm9lwwkghl2ylekv3uzs7jfv8gfw2ptrks5q3ey5gy23fr3ajr8gxe9vyr0yg4as93efydve7cxtxzukgtdcpg0mwsfpjgkv6avq7g5r7awkmy5fvr4gc246exqteg6na2mwamrcxxrsgag2y2kr98r47l2y7wrssfrgs9n5j9hw0g4xkchdxatlysv3zdwmsum9lhndysytszpu6pajkxfzfttgrpq8um4jnq3dg9hv990v83s0v8x4tcwvktg2qheyu673yyyc875j4g2jm532l93n6967v2j5t6znfg8fgqq0vs8rccgf03ktk4fjgeykkpkc2vkusn9raukkjh3carsjmmyfvdrstyggydk2mrfwgaxzrp3h930face6r2hx2wzyd9pzepz5vmjk26j425x46af4w8uy0fqx2utfvy3gjak7nut4lsrjmqfzckp54dw4km6tcv8wez9c6mh7lxtaut3h8fez8erypd2cztlcxjmd23l5epvnw3j8s2mdn653v0704jvsnrv5a650e0jjkd6enqn3dmmm79huu4pdz2y5lz69z08v3c9w0jn5m0qntp2n0wszf9hxfqqmwasqlempmchwwgdk7rcxjpd2msys6mzv8jwefecxnze9qax8pyvgd34vv9lcu4sw78zjp6x7k4jn4ezv4pl5nurvu8kwcu8u42jdnphtqqdxm5cq50q2wpylsznzwr294nen9z7lvumv6pe6fw8xye3qcww2ysqkqd44uddgc6pwje4gjpagngv5w4e59w9xqrnpunzfht52knjq4m8kz6vp4gqa433zd30v0px9dwgj3n4ef64vta2qc2lkgtwhsjvsuu5dgzxl3yqt3t8q8685x9vugu5x8kykg06w5ugy45swtpgpqycma6cefufsyfhqu9d5sn68j5uskzvp6tcv43j2dxnsu6ntwt3qdgu45d20fc3cc0htggevayq2tgq8zvznjlgxd4ka92d5watrx2p2jvuqvc4fzu98xwul9fy93uk52vtxmdkerj6cfqrw6qygndmdzkg94y9sgsnwz2vrzqkv5a4y7cvkkzvwc6frtqfr7dcvskrmh48t8lhpp3wrj9yu6pn4lwqhdlmjz065hxvjvh39ppgu75665hgzxh3jh7z9r9dlw30rn3catqp0ldtykvn67nfewpfhl36kdqs9en6vwfnfr8vqsdp86j56gpt8cae9th46q2f24mcxlefyw3pxk5mnvrecxzaaack80crrrzrscsdd0607fm0mfg9gvryzpspp3va3vc2vgr9a3xpg66tjh3gqzmf20gnxf9jzfsmnmj2jae6tdcaqjt0423m3kfdg0z5uln2jh7rddsp3gp2z7ywq9frxn4cvwwl8rvkja70k2naxkwtr8wkzhx6jlt667wdhp4ess6sgnf9fy5wjtz90y4574kyq0dmc9c2tr7zhsj7tjr2k4gthkqh58dsy6wuz0a3xnp2y9dx9055y583rt4lwkr87ny9pd5c9q5et0qgzzyazgh2xvweag5dgh7gd3gvru5wp2qjqa2qsapsttucr2lzwekues2sugfqeq53z2zma365nj0nkpgu6cjn5pgylm5kvm0ms2pxn8wzeg8dzktkzag6e0rhk8v9htdfej7wu9t64nt34d253qc2rrqs3r9ucuzgvxzru8g69dxrznlsl2t6x7dkxp22furv0r9kyva07yn3xd4n8ucjtppferpxzjcrjvguyvd9vmntfrkyg506hxcf6at05cnk25ax78yqj2n5hz0mjsydsvame409akvhxuk4f4qpc0rvz0cc3ukg4lwqxrtxn8dwh4mvqyjce5f6kyxh73hsa8kfyxpsrxrce56yefsjcj72ka20h39tglzrtcnfc3a0";
        };
        secrets = {
          "gh-token" = {
            recipients = ["all-hosts"];
            mode = "0444";
          };
          "raf-token" = {
            recipients = ["all-hosts"];
            owner = "nobody";
            group = "rafware";
            mode = "0440";
          };
          "nix-cache-key".recipients = ["all-hosts"];
        };
        storage = inputs.super-secret;
      };
    };

    nixosModules.secrets.imports = [self.commonModules.secrets];

    darwinModules.secrets.imports = [
      inputs.nix-secrets.darwinModules.default
      self.commonModules.secrets
    ];
  };
}
