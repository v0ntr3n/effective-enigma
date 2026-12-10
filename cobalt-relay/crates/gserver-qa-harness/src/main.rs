#![forbid(unsafe_code)]

use std::env;
use std::sync::atomic::Ordering;
use std::thread;
use std::time::Duration;

use gserver_qa_harness::fuzzer::{run_deterministic_fuzz_campaign, DEFAULT_FUZZ_SEED};
use gserver_qa_harness::http_gateway::{HttpGatewayConfig, HttpSdkGateway};
use gserver_qa_harness::server::{GameServerConfig, GameTcpServer};

fn main() {
    let args: Vec<String> = env::args().collect();
    let (mut serve_mode, mut http_addr, mut tcp_addr, mut fuzz_iters) = (
        false,
        "127.0.0.1:18080".to_string(),
        "127.0.0.1:18160".to_string(),
        2_500usize,
    );

    let mut i = 1;
    while i < args.len() {
        match args[i].as_str() {
            "--serve" => serve_mode = true,
            "--http-addr" if i + 1 < args.len() => {
                http_addr = args[i + 1].clone();
                i += 1;
            }
            "--tcp-addr" if i + 1 < args.len() => {
                tcp_addr = args[i + 1].clone();
                i += 1;
            }
            "--fuzz-iters" if i + 1 < args.len() => {
                if let Ok(n) = args[i + 1].parse() {
                    fuzz_iters = n;
                }
                i += 1;
            }
            "--help" | "-h" => {
                println!("Usage: gserver-qa-harness [--fuzz-iters N] | --serve [--http-addr ADDR] [--tcp-addr ADDR]");
                return;
            }
            _ => {}
        }
        i += 1;
    }

    if serve_mode {
        let game_server = GameTcpServer::start(&tcp_addr, GameServerConfig::default())
            .expect("bind GameTcpServer");
        let bound_tcp = game_server.local_addr();
        let http_cfg = HttpGatewayConfig {
            game_tcp_host: bound_tcp.ip().to_string(),
            game_tcp_port: bound_tcp.port(),
            ..HttpGatewayConfig::default()
        };
        let http_gateway =
            HttpSdkGateway::start(&http_addr, http_cfg).expect("bind HttpSdkGateway");
        println!(
            "[gserver-qa-harness] HTTP=http://{} TCP={bound_tcp}",
            http_gateway.local_addr()
        );
        loop {
            thread::sleep(Duration::from_secs(5));
            let tel = game_server.telemetry();
            println!(
                "[telemetry] http_reqs={} tcp_accepted={} active={} rpcs={} rejected_dos={}",
                http_gateway
                    .metrics()
                    .total_requests
                    .load(Ordering::Relaxed),
                tel.accepted_connections.load(Ordering::Relaxed),
                tel.active_connections.load(Ordering::Relaxed),
                tel.valid_rpcs_handled.load(Ordering::Relaxed),
                tel.rejected_oversized_frames.load(Ordering::Relaxed),
            );
        }
    } else {
        let r = run_deterministic_fuzz_campaign(DEFAULT_FUZZ_SEED, fuzz_iters);
        println!(
            "[gserver-qa-harness] PASS: roundtrips={} amf3_mut={} zlib_mut={} frame_mut={} http_mut={}",
            r.structured_roundtrips, r.mutated_amf3_cases, r.mutated_zlib_cases, r.mutated_frame_cases, r.mutated_http_cases
        );
    }
}
