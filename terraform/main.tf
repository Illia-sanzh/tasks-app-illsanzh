terraform {
    required_providers {
        docker = {
            source = "kreuzwerker/docker"
            version = "4.7.0"
        }
    }
}

provider "docker" {}

resource "docker_image" "web" {
    name = "nginx:1.31.9"
}


data "docker_image" "local_image" {
  name = "tasks-api_image"
}

resource "docker_network" "private_network" {
    name="tasks-network"
}

resource "docker_image" "tasks-api" {
  name  = "tasks-api"
  build {
    context = "../services/tasks-api/"
    tag = ["tasks-api:local"]
    build_args = {
        "foo: "zoo"
    }
  }
}

resource "docker_image" "title-normalizer" {
  name  = "title-normalizer"
  build {
    context = "../services/title-normalizer/"
    tag = ["title-normalizer:local"]
    build_args = {
        "foo: "zoo"
    }
  }
}


resource "docker_container" "tasks-api" {
  name  = "tasks-api"
  image = data.docker_image.local_image.name
  env {
    NORMALIZER_URL = "http://${docker_container.title-normalizer.name}:5001
  }
  ports {
    internal = 5000
    external = 5000
  }
  network_advanced {
    name = ${docker_network.tasks-network.name}
  }
}

resource "docker_container" "title-normalizer" {
  name  = "title-normalizer"
  image = data.docker_image.local_image.name


  ports {
    internal = 5001
    external = 5001
  }
  network_advanced {
    name = ${docker_network.tasks-network.name}
  }
}