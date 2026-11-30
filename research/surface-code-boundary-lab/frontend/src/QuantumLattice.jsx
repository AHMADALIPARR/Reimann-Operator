# SPDX-License-Identifier: AGPL-3.0-or-later
#
# Copyright (C) 2026 SnapKitty Collective
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU Affero General Public License
# as published by the Free Software Foundation, either version 3
# of the License, or (at your option) any later version.

import React, { useRef, useEffect, useState } from 'react'
import { Canvas, useFrame } from '@react-three/fiber'
import { Line } from '@react-three/drei'
import * as THREE from 'three'

const LATTICE_SIZE = 1000; 
const tempObject = new THREE.Object3D();
const tempColor = new THREE.Color();
